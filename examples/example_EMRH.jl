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
using DataFrames
using PrettyTables
using TimeStruct
using EnergyModelsBase
using EnergyModelsInputs
using EnergyModelsRecedingHorizon

const EMInp = EnergyModelsInputs
const EMRH = EnergyModelsRecedingHorizon

optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

# The example is based on the example `storage_end_value.jl` of `EnergyModelsRecedingHorizon`:
#   https://github.com/EnergyModelsX/EnergyModelsRecedingHorizon.jl/blob/main/examples/storage_end_value.jl
# The data for model is located in the folder `data`
datafolder = joinpath(pkgdir(EnergyModelsInputs), "examples", "data", "EMRH")

# Variables for the individual entries of the time structure
# The 12 operational periods of the full problem have a varying length
op_duration = [1, 2, 1, 4, 1, 3, 1, 3, 1, 2, 1, 4]
operational_periods = SimpleTimes(op_duration)

# Creation of the time structure
𝒯 = TwoLevel(1, sum(op_duration), operational_periods)

# Define the case type and the file in which the case is described
casetype = BaseCase("case")

# Building the case and model
case, modeltype = setup_case(datafolder, RecHorOperationalModel, 𝒯, casetype)

# Add the horizon to the case description
ℋ = DurationHorizons([duration(t) for t ∈ 𝒯], 8, 4)
case.misc[:horizons] = ℋ

"""
    process_future_value_results(res_full, res_emrh, case)

Function for processing the results to be represented in the a table afterwards.
"""
function process_future_value_results(res_full, res_emrh, case)
    # Extract individual values from the case structure
    𝒩 = get_nodes(case)
    src = EMInp.match_node("source_el", 𝒩)
    snk = EMInp.match_node("demand_el", 𝒩)
    stor = EMInp.match_node("storage", 𝒩)

    # Extract the data from the full results
    buy_full = filter(r -> r.x1 == src, res_full[:cap_use])
    sell_full = filter(r -> r.x1 == snk, res_full[:cap_use])
    lvl_full = filter(r -> r.x1 == stor, res_full[:stor_level])

    # Extract the data from the EMRH results with future value
    buy_emrh = filter(r -> r.x1 == src, res_emrh[:cap_use])
    sell_emrh = filter(r -> r.x1 == snk, res_emrh[:cap_use])
    lvl_emrh = filter(r -> r.x1 == stor, res_emrh[:stor_level])

    # Combine both into single dataframes
    buy = innerjoin(buy_full, buy_emrh, on = [:x1, :x2]; makeunique=true)
    select!(buy, :x2 => (x -> repr.(x)) => :Period, :y => :full, :y_1 => :RH)
    sell = innerjoin(sell_full, sell_emrh, on = [:x1, :x2]; makeunique=true)
    select!(sell, :x2 => (x -> repr.(x)) => :Period, :y => :full, :y_1 => :RH)
    lvl = innerjoin(lvl_full, lvl_emrh, on = [:x1, :x2]; makeunique=true)
    select!(lvl, :x2 => (x -> repr.(x)) => :Period, :y => :full, :y_1 => :RH)
    return buy, sell, lvl
end

# Run the model without the receding horizon framework, but with the future value
m = run_model(case, modeltype, optimizer)
res_full = EMRH.get_results_df(m)

# Run the model with the receding horizon framework and the future value
res_emrh = run_model_rh(case, modeltype, optimizer);

# Extract the individual data frames for the analysis
buy, sell, lvl = process_future_value_results(res_full, res_emrh, case)

@info "The following tables compare both the full (with the future value) and the\n" *
    "receding horizon problem with and inclusion of the future value.\n" *
    "The problem is solved 6 times in the receding horizon framework."
@info "Buying from the market"
pretty_table(buy)

@info "Selling to the market"
pretty_table(sell)

@info "Storage level"
pretty_table(lvl)
