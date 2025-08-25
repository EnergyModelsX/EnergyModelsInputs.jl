using Pkg
# Activate the local environment including EnergyModelsCO2, HiGHS, PrettyTables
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
using EnergyModelsCO2
using TimeStruct
using PrettyTables

const EMInp = EnergyModelsInputs
optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

# The example is based on the example `ccs_retrofit.jl` of `EnergyModelsCO2`:
#   https://github.com/EnergyModelsX/EnergyModelsCO2.jl/blob/main/examples/ccs_retrofit.jl
# The data for model is located in the folder `data/EMCO2/Default`
datafolder = joinpath(pkgdir(EnergyModelsInputs), "examples", "data", "EMCO2")

# Variables for the individual entries of the time structure
op_duration = 2 # Each operational period has a duration of 2 h
op_number = 4   # There are in total 4 operational periods in each strategic period
operational_periods = SimpleTimes(op_number, op_duration)

# The total time within a strategic period is given by 8760 h, corresponding to a full year
# This implies that the individual operational period are scaled:
# Each operational period is scaled with a factor of 8760/2/4 = 1095
op_per_strat = 8760

# Creation of the time structure
sp_duration = 10 # Each strategic period has a duration of 10 a
sp_number = 2   # There are in total 2 strategic periods
𝒯 = TwoLevel(sp_number, sp_duration, operational_periods; op_per_strat)

# Define the case type and the file in which the case is described
casetype = BaseCase("case_retrofit")

# Building the case and model
m, case, modeltype = setup_case_model(datafolder, OperationalModel, 𝒯, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)

"""
    process_co2_retrofit_results(m, case)

Function for processing the results to be represented in the a table afterwards.
"""

function process_co2_retrofit_results(m, case)
    # Extract the nodes and resources from the data
    𝒩 = get_nodes(case)
    ccgt = EMInp.match_node("ccgt", 𝒩)
    ccs = EMInp.match_node("ccs_unit", 𝒩)

    𝒫 = get_products(case)
    CO2 = EMInp.match_resource("CO2", 𝒫)
    CO2_proxy = EMInp.match_resource("CO2_proxy", 𝒫)
    ng = EMInp.match_resource("ng", 𝒫)

    ccgt_out = sort(                    # Outlet CO₂ flow from the CCGT
            JuMP.Containers.rowtable(
                value,
                m[:flow_out][ccgt, :, CO2_proxy];
                header = [:t, :outlet],
        ),
        by = x -> x.t,
    )
    ccs_in = sort(                      # Inlet natural gas flow to the CO₂ capture unit
            JuMP.Containers.rowtable(
                value,
                m[:flow_in][ccs, :, ng];
                header = [:t, :inlet],
        ),
        by = x -> x.t,
    )
    ccs_out = sort(                      # Outlet CO₂ flow from the CO₂ capture unit
            JuMP.Containers.rowtable(
                value,
                m[:flow_out][ccs, :, CO2];
                header = [:t, :outlet],
        ),
        by = x -> x.t,
    )


    # Set up the individual named tuples as a single named tuple
    table = [(
            t = repr(con_1.t), ccgt_c02_out = round(Int64, con_1.outlet),
            ccs_ng_in = round(Int64, con_2.inlet),
            ccs_C02_out = round(con_3.outlet; digits=2),
        ) for (con_1, con_2, con_3) ∈ zip(ccgt_out, ccs_in, ccs_out)
    ]
    return table
end

# Display some results
table = process_co2_retrofit_results(m, case)

@info(
    "Individual results from the flow balances:\n" *
    "The results show that the CO₂ capture node requires 1 MWh NG/t CO₂. The total\n" *
    "captured CO₂ is larger than the inlet flow to the CCS node as we also capture\n" *
    "CO₂ from the natural gas feed corresponding to 0.2 x 166 = 33.2.\n" *
    "The final capture rate of 90 % is them applied to both CO₂ streams."
)
pretty_table(table)
