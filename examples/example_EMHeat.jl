using Pkg
# Activate the local environment including EnergyModelsInputs, HiGHS, PrettyTables, and other
# required packages
Pkg.activate(@__DIR__)
# Use dev version if run as part of tests
haskey(ENV, "EMX_TEST") && Pkg.develop(path=joinpath(@__DIR__,".."))
# Install the dependencies
Pkg.instantiate()

# Import the required packages
using HiGHS
using JuMP
using EnergyModelsBase
using EnergyModelsInputs
using EnergyModelsHeat
using TimeStruct
using PrettyTables

const EMInp = EnergyModelsInputs
optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

# The example is based on the example `district_heating.jl` of `EnergymodelsHeat`:
#   https://github.com/EnergyModelsX/EnergyModelsHeat.jl/blob/main/examples/district_heating.jl
# The data for model is located in the folder `data/EMHeat/Default`
datafolder = joinpath(pkgdir(EnergyModelsInputs), "examples", "data", "EMHeat")

# Variables for the individual entries of the time structure
op_duration = 2 # Each operational period has a duration of 2 h
op_number = 12  # There are in total 12 operational periods in each strategic period
operational_periods = SimpleTimes(op_number, op_duration)

# The total time within a strategic period is given by 8760 h, corresponding to a full year
# This implies that the individual operational period are scaled:
# Each operational period is scaled with a factor of 8760/(2*12) = 365
op_per_strat = 8760

# Creation of the time structure
sp_duration = 1 # Each strategic period has a duration of 1 year
sp_number = 1   # There is only a single strategic period
𝒯 = TwoLevel(sp_number, sp_duration, operational_periods; op_per_strat)

# Define the case type and the file in which the case is described
casetype = BaseCase("case_district_heat")

# Building the case and model
m, case, modeltype = setup_case_model(datafolder, OperationalModel, 𝒯, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)

"""
    process_district_heating_results(m, case)

Function for processing the results to be represented in the a table afterwards.
"""
function process_district_heating_results(m, case)
    # Extract all nodes
    𝒩 = get_nodes(case)
    electricity_source = EMInp.match_node("electricity_source", 𝒩)
    heat_pump = EMInp.match_node("heat_pump", 𝒩)
    TES = EMInp.match_node("thermal_energy_storage", 𝒩)
    heat_demand = EMInp.match_node("ht_heat_demand", 𝒩)

    # Extract all resources
    𝒫 = get_products(case)
    HeatLT = EMInp.match_resource("heat_lt", 𝒫)

    # Extract all links
    ℒ = get_links(case)
    dh_pipe = filter(l -> isa(l, DHPipe), ℒ)[1]
    𝒯 = get_time_struct(case)

    # District heating variables
    DHPipe_input = JuMP.Containers.rowtable(        # Flow into the link
        value,
        m[:link_in][dh_pipe, collect(𝒯), HeatLT];
        header = [:t, :DHPipe_input],
    )
    DHPipe_output = JuMP.Containers.rowtable(       # Flow from the link
        value,
        m[:link_out][dh_pipe, collect(𝒯), HeatLT];
        header = [:t, :DHPipe_output],
    )

    # Heatpump and storage variables
    hp_use = JuMP.Containers.rowtable(              # Capacity utilization heat pump
        value,
        m[:cap_use][heat_pump, collect(𝒯)];
        header = [:t, :cap_use],
    )
    dem_use = JuMP.Containers.rowtable(             # Demand satisfaction
        value,
        m[:cap_use][heat_demand, collect(𝒯)];
        header = [:t, :cap_use],
    )
    stor_lvl = JuMP.Containers.rowtable(            # Storage level
        value,
        m[:stor_level][TES, collect(𝒯)];
        header = [:t, :level],
    )

    # Electricity variables
    el_price = [(t = op, price = opex_var(electricity_source, op)) for op ∈ 𝒯]
    el_use = JuMP.Containers.rowtable(             # Demand satisfaction
        value,
        m[:cap_use][electricity_source, collect(𝒯)];
        header = [:t, :cap_use],
    )

    # Set up the individual named tuples as a single named tuple
    table = [
        (
            t = repr(con_1.t),
            pipe_input = round(con_1.DHPipe_input, digits = 2),
            pipe_output = round(con_2.DHPipe_output, digits = 2),
            HP_use = round(con_3.cap_use, digits = 2),
            demand = round(con_4.cap_use, digits = 2),
            TES_level = round(con_5.level, digits = 2),
            power_cost = round(con_6.price, digits = 2),
            power_use = round(con_7.cap_use, digits = 2),
        ) for (con_1, con_2, con_3, con_4, con_5, con_6, con_7) ∈
        zip(DHPipe_input, DHPipe_output, hp_use, dem_use, stor_lvl, el_price, el_use)
    ]
    return table
end

# Display some results
table = process_district_heating_results(m, case)
@info(
    "Operational periods 1-4:\n" *
    "The loss for the district heating pipeline is only depending on the temperature difference,\n" *
    "but not the amount of transported energy.\n" *
    "The heat pump is initially used at a reduced capacity due to the lack of demand for filling\n" *
    "the storage (at max rate), but starts being used to satisfy the demand in periods 3 and 4.\n" *
    "The losses in the thermal energy storage are proportional to the previous level, and hence,\n" *
    "higher at high storage volumes."
)
pretty_table(table[1:4])

@info(
    "Operational periods 5-8:\n" *
    "The heat pump is used at maximum to satisfy the deman while in period 8 its utilization \n" *
    "exceeds the demand to increase the storage level of the TES at the maximum charge capacity."
)
pretty_table(table[5:8])

@info(
    "Operational periods 9-12:\n" *
    "The storage level is increased in both period 9 and 10 to cover the high demand in the\n" *
    "subsequent periods. The slightly increased storage usage in period 12 compared to 11 is\n" *
    "due to the higher electricity price in period 12"
)
pretty_table(table[9:12])
