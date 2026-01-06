using Pkg
# Activate the local environment including EnergyModelsInputs, HiGHS, PrettyTables, and other
# required packages
Pkg.activate(@__DIR__)
# Use dev version if run as part of tests
haskey(ENV, "EMX_TEST") && Pkg.develop(path=joinpath(@__DIR__, ".."))
# Install the dependencies
Pkg.instantiate()

# Import the required packages
using HiGHS
using JuMP
using EnergyModelsBase
using EnergyModelsInputs
using EnergyModelsRenewableProducers
using TimeStruct
using PrettyTables

const EMInp = EnergyModelsInputs
optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

# The example is based on the example `detailed_hydro_power.jl` of `EnergyModelsRenewableProducers`:
#   https://github.com/EnergyModelsX/EnergyModelsRenewableProducers.jl/blob/main/examples/detailed_hydro_power.jl
# The data for model is located in the folder `data/EMRP/Default`
datafolder = joinpath(pkgdir(EnergyModelsInputs), "examples", "data", "EMRP")

# Variables for the individual entries of the time structure
op_duration = [1, 1, 2, 3] .* 24    # Operational period duration in h
op_number = length(op_duration)     # Number of operational periods
operational_periods = SimpleTimes(op_number, op_duration)

# The number of operational periods times the duration of the operational periods represents
# the strategic period duration.
# This implies, that a strategic period is 7*24 times longer than an operational period, in
# total 168 h (1 week)
op_per_strat = sum(op_duration)

# Creation of the time structure
sp_duration = 1 # Each strategic period has a duration of 1 week
sp_number = 2   # There are two strategic periods
𝒯 = TwoLevel(sp_number, sp_duration, operational_periods; op_per_strat)

# Define the case type and the file in which the case is described
casetype = BaseCase("case_hydro_detailed")

# Building the case and model
m, case, modeltype = setup_case_model(datafolder, OperationalModel, 𝒯, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)

"""
    process_det_hydro_results(m, case)

Function for processing the results to be represented in the a table afterwards.
"""
function process_det_hydro_results(m, case)
    # Extract the nodes and the first strategic period from the data
    𝒩 = get_nodes(case)
    upper = EMInp.match_node("reservoir_up", 𝒩)
    lower = EMInp.match_node("reservoir_down", 𝒩)
    generator_up = EMInp.match_node("hydro_gen_up", 𝒩)
    generator_low = EMInp.match_node("hydro_gen_down", 𝒩)
    pump = EMInp.match_node("hydro_pump", 𝒩)
    sp1 = first(strategic_periods(get_time_struct(case)))

    # System variables
    lvl_up = JuMP.Containers.rowtable(      # Upper reservoir level
        value,
        m[:stor_level][upper, collect(sp1)];
        header=[:t, :level],
    )
    lvl_low = JuMP.Containers.rowtable(     # Lower reservoir level
        value,
        m[:stor_level][lower, collect(sp1)];
        header=[:t, :level],
    )
    gen_up = JuMP.Containers.rowtable(      # Upper generator
        value,
        m[:cap_use][generator_up, collect(sp1)];
        header=[:t, :gen],
    )
    gen_low = JuMP.Containers.rowtable(     # Lower generator
        value,
        m[:cap_use][generator_low, collect(sp1)];
        header=[:t, :gen],
    )
    pump_l = JuMP.Containers.rowtable(      # Pump
        value,
        m[:cap_use][pump, collect(sp1)];
        header=[:t, :gen],
    )

    # Set up the individual named tuples as a single named tuple
    table = [
        (
            t               = repr(con_1.t),
            Upper_level     = round(con_1.level; digits=2),
            Lower_level     = round(con_2.level; digits=2),
            Upper_generator = round(con_3.gen; digits=2),
            Lower_generator = round(con_4.gen; digits=2),
            Pump            = round(con_5.gen; digits=2),
        ) for (con_1, con_2, con_3, con_4, con_5) ∈
        zip(lvl_up, lvl_low, gen_up, gen_low, pump_l)
    ]
    return table
end

# Display some results
table = process_det_hydro_results(m, case)
@info(
    "Individual results from the hydro power system:\n" *
    " - Generation and pumping never occurs simultaneously.\n" *
    " - It is beneficial to limit the production to the periods with high prices while\n" *
    "   buying from the market at low prices for pumping between the reservoirs.\n" *
    " - The lower reservoir is not emptied in `sp1-t4` to be able to pump water in `sp1-1`\n" *
    "   to the upper reservoir at low prices.\n"
)
pretty_table(table)
