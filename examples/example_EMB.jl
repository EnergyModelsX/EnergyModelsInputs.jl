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
using EnergyModelsInvestments
using TimeStruct
using PrettyTables

const EMInp = EnergyModelsInputs
optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

# The example is based on the example `network.jl` of `EnergyModelsBase`:
#   https://github.com/EnergyModelsX/EnergyModelsBase.jl/blob/main/examples/network.jl
# The data for model is located in the folder `data`
datafolder = joinpath(pkgdir(EnergyModelsInputs), "examples", "data", "EMB")

# Variables for the individual entries of the time structure
op_duration = 2 # Each operational period has a duration of 2
op_number = 4   # There are in total 4 operational periods
operational_periods = SimpleTimes(op_number, op_duration)

# The number of operational periods times the duration of the operational periods, which
# can also be extracted using the function `duration` of a `SimpleTimes` structure.
# This implies, that a strategic period is 8 times longer than an operational period.
op_per_strat = op_duration * op_number

# Creation of the time structure
𝒯 = TwoLevel(4, 1, operational_periods; op_per_strat)

# Define the case type and the file in which the case is described
casetype = BaseCase("case")

# Building the case and model
m, case, modeltype = setup_case_model(datafolder, OperationalModel, 𝒯, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)

# Display some results
𝒩 = get_nodes(case)
ng_ccs_pp = EMInp.match_node("power_plant_ng_ccgt_ccs", 𝒩)
coal_pp = EMInp.match_node("power_plant_coal", 𝒩)
@info("Capacity usage of the coal power plant")
pretty_table(
    JuMP.Containers.rowtable(
        value,
        m[:cap_use][coal_pp, :];
        header = [:t, :Value],
    ),
)
@info("Capacity usage of the natural gas + CCS power plant")
pretty_table(
    JuMP.Containers.rowtable(
        value,
        m[:cap_use][ng_ccs_pp, :];
        header = [:t, :Value],
    ),
)

# It is also possible to conduct investment analysis. The changes to the core structure
# required for switching from the operational model to the investment model is implemented
# using the storyline concept. The example is given `network_invest.jl` of `EnergyModelsBase`:
#   https://github.com/EnergyModelsX/EnergyModelsBase.jl/blob/main/examples/network_invest.jl

# We must update the time structure and devlare the storyline type
𝒯 = TwoLevel(4, 1, SimpleTimes(4, 2); op_per_strat = 8760)
storyline = RefStoryline("storyline")

# Building the case and model
m, case, modeltype = setup_case_model(datafolder, InvestmentModel, 𝒯, storyline, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)

# Display some results
𝒩 = get_nodes(case)
ng_ccs_pp = EMInp.match_node("power_plant_ng_ccgt_ccs", 𝒩)
CO2_stor = EMInp.match_node("co2_storage", 𝒩)
@info(
    "Invested capacity for the natural gas plant in the beginning of the individual strategic periods"
)
pretty_table(
    JuMP.Containers.rowtable(
        value,
        m[:cap_add][ng_ccs_pp, :];
        header = [:StrategicPeriod, :InvestCapacity],
    ),
)
@info(
    "Invested capacity for the CO2 storage in the beginning of the individual strategic periods"
)
pretty_table(
    JuMP.Containers.rowtable(
        value,
        m[:stor_charge_add][CO2_stor, :];
        header = [:StrategicPeriod, :InvestCapacity],
    ),
)
