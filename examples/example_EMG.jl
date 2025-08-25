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
using EnergyModelsGeography
using EnergyModelsInputs
using EnergyModelsInvestments
using TimeStruct
using PrettyTables

const EMInp = EnergyModelsInputs
const EMGExt = Base.get_extension(EMInp, :EMGExt)
optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

# The example is based on the example `network.jl` of `EnergyModelsGeography`:
#   https://github.com/EnergyModelsX/EnergyModelsGeography.jl/blob/main/examples/network.jl
# The data for model is located in the folder `data`
datafolder = joinpath(pkgdir(EnergyModelsInputs), "examples", "data", "EMG")

# Variables for the individual entries of the time structure
op_duration = 4 # Each operational period has a duration of 4
op_number = 4   # There are in total 4 operational periods
operational_periods = SimpleTimes(op_number, op_duration)

# The number of operational periods times the duration of the operational periods, which
# can also be extracted using the function `duration` of a `SimpleTimes` structure.
# This implies, that a strategic period is 8 times longer than an operational period.
op_per_strat = op_duration * op_number

# Creation of the time structure
𝒯 = TwoLevel(2, 1, operational_periods; op_per_strat)

# Define the case type and the file in which the case is described
casetype = GeoBaseCase("case_geo")

# Building the case and model
m, case, modeltype = setup_case_model(datafolder, OperationalModel, 𝒯, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)

"""
    process_network_results(m, case)

Function for processing the results to be represented in the a table afterwards.
"""
function process_network_results(m, case)
    # Extract the nodes from the data
    𝒩 = get_nodes(case)
    coal_pp = EMInp.match_node("Coal_Coal_power_plant", 𝒩)
    demand_1 = EMInp.match_node("Coal_Electricity_demand", 𝒩)
    ng_ccs_pp = EMInp.match_node("NG_NG+CCS_power_plant", 𝒩)
    demand_2 = EMInp.match_node("NG_Electricity_demand", 𝒩)

    # Extract the transmission modes from the data
    ℳ = modes(get_transmissions(case))
    power_line = EMGExt.match_mode("ng_area_coal_area-power_line", ℳ)
    co2_pipe = EMGExt.match_mode("ng_area_coal_area-co2_pipeline", ℳ)

    # Transmission variables
    pl_in = sort(                   # Inlet to the power line
            JuMP.Containers.rowtable(
                value,
                m[:trans_in][power_line, :];
                header = [:t, :val],
        ),
        by = x -> x.t,
    )
    pl_out = sort(                  # Outlet from the power line
            JuMP.Containers.rowtable(
                value,
                m[:trans_out][power_line, :];
                header = [:t, :val],
        ),
        by = x -> x.t,
    )
    coal_pp_cap_use = sort(        # coal pp capacity usage
            JuMP.Containers.rowtable(
                value,
                m[:cap_use][coal_pp, :];
                header = [:t, :val],
        ),
        by = x -> x.t,
    )
    ng_ccs_pp_cap_use = sort(       # CCGT capacity usage
            JuMP.Containers.rowtable(
                value,
                m[:cap_use][ng_ccs_pp, :];
                header = [:t, :val],
        ),
        by = x -> x.t,
    )
    deficit_1 = sort(               # Deficit of the demand in area 1
            JuMP.Containers.rowtable(
                value,
                m[:sink_deficit][demand_1, :];
                header = [:t, :val],
        ),
        by = x -> x.t,
    )
    deficit_2 = sort(               # Deficit of the demand in area 2
            JuMP.Containers.rowtable(
                value,
                m[:sink_deficit][demand_2, :];
                header = [:t, :val],
        ),
        by = x -> x.t,
    )

    # Set up the individual named tuples as a single named tuple
    table = [(
            t = repr(con_1.t),
            power_line_in = round(con_1.val; digits=1),
            power_line_out = round(con_2.val; digits=1),
            usage_coal_pp = round(con_3.val; digits=1),
            usage_ng_pp = round(con_4.val; digits=1),
            deficit_area_1 = round(con_5.val; digits=1),
            deficit_area_2 = round(con_6.val; digits=1),
        ) for (con_1, con_2, con_3, con_4, con_5, con_6) ∈
        zip(pl_in, pl_out, coal_pp_cap_use, ng_ccs_pp_cap_use, deficit_1, deficit_2)
    ]
    return table
end

# Display some results
table = process_network_results(m, case)

@info(
    "Individual results from the simple network:\n" *
    "Negative values correspond to flow from area 1 to area 2 while positive values \n" *
    "correspond to flow from area 2 to area 1.\n\n" *
    "The power flow between the different regions is governed by the increasing demand in\n" *
    "area 2 in operational period 3 in which the additional demand must be supplied by\n" *
    "area 1. In addition, the limit on CO₂ emissions forces a limited use of the coal\n" *
    "power plant already in one of the other operational periods in strategic period 1\n" *
    "as well as increased usage of the NG power plant in strategic period 2, including\n" *
    "increased power transmission to area 1. Due to the higher deficit penalty, the\n" *
    "deficit is occuring in area 2.\n\n" *
    "The total electricity generation is higher than the total demand due to the demand\n" *
    "for transporting and storing the CO₂ as well as the transmission losses."
)
pretty_table(table)

# It is also possible to conduct investment analysis. The changes to the core structure
# required for switching from the operational model to the investment model is implemented
# using the storyline concept. The example is given `investments.jl` of `EnergyModelsGeography`:
#   https://github.com/EnergyModelsX/EnergyModelsGeography.jl/blob/main/examples/investments.jl

# We must update the time structure and devlare the storyline type
𝒯 = TwoLevel(2, 1, SimpleTimes(4, 4); op_per_strat = 8760)
storyline = RefStoryline("storyline")

# Building the case and model
m, case, modeltype = setup_case_model(datafolder, InvestmentModel, 𝒯, storyline, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)

"""
    process_investment_results(m, case)

Function for processing the results to be represented in the a table afterwards.
"""
function process_investment_results(m, case)
    # Extract the transmission modes from the data
    ℳ = modes(get_transmissions(case))
    power_line = EMGExt.match_mode("ng_area_coal_area-power_line", ℳ)
    co2_pipe = EMGExt.match_mode("ng_area_coal_area-co2_pipeline", ℳ)

    # Extract the strategic periods from the case
    𝒯ⁱⁿᵛ = strategic_periods(get_time_struct(case))
    sp_1 = first(𝒯ⁱⁿᵛ)
    sp_2 = last(𝒯ⁱⁿᵛ)

    # Transmission variables
    pl_add = sort(                  # Added capacity of the power line
            JuMP.Containers.rowtable(
                value,
                m[:trans_cap_add][power_line, :];
                header = [:t_inv, :val],
        ),
        by = x -> x.t_inv,
    )
    pl_inst = sort(                  # Total capacity of the power line
            JuMP.Containers.rowtable(
                value,
                m[:trans_cap_current][power_line, :];
                header = [:t_inv, :val],
        ),
        by = x -> x.t_inv,
    )
    pl_max_use = [
        (t_inv = sp_1, val = maximum([-value.(m[:trans_in])[power_line, t] for t ∈ sp_1]))
        (t_inv = sp_2, val = maximum([value.(m[:trans_out])[power_line, t] for t ∈ sp_2]))
    ]
    co2_add = sort(                  # Added capacity of the CO₂ pipeline
            JuMP.Containers.rowtable(
                value,
                m[:trans_cap_add][co2_pipe, :];
                header = [:t_inv, :val],
        ),
        by = x -> x.t_inv,
    )
    co2_inst = sort(                  # Total capacity of the CO₂ pipeline
            JuMP.Containers.rowtable(
                value,
                m[:trans_cap_current][co2_pipe, :];
                header = [:t_inv, :val],
        ),
        by = x -> x.t_inv,
    )
    co2_max_use = [
        (t_inv = sp_1, val = maximum([value.(m[:trans_in])[co2_pipe, t] for t ∈ sp_1]))
        (t_inv = sp_2, val = maximum([value.(m[:trans_in])[co2_pipe, t] for t ∈ sp_2]))
    ]

    # Set up the individual named tuples as a single named tuple
    table = [(
            t_inv = repr(con_1.t_inv),
            power_line_add = round(con_2.val; digits=1),
            power_line_inst = round(con_1.val; digits=1),
            power_line_max_use = round(con_3.val; digits=1),
            co2_pipe_add = round(con_5.val; digits=1),
            co2_pipe_inst = round(con_4.val; digits=1),
            co2_pipe_max_use = round(con_6.val; digits=1),
        ) for (con_1, con_2, con_3, con_4, con_5, con_6) ∈
        zip(pl_inst, pl_add, pl_max_use, co2_inst, co2_add, co2_max_use)
    ]
    return table
end

# Display some results
table = process_investment_results(m, case)

@info(
    "Individual results from the simple network:\n" *
    "The optimization results in investing in both the CO₂ pipeline and the power line.\n" *
    "The power line only invests in the required capacity in each strategic period as it\n" *
    "allows for continuous investments. The CO₂ pipeline is however modelled as semi-\n" *
    "continuous investment with a minimum capacity addition of 5 t/h if investments occur.\n" *
    "As a consequence, it overinvests in the first strategic period to account for the\n" *
    "required capacity in the second strategic period.\n"
)
pretty_table(table)
