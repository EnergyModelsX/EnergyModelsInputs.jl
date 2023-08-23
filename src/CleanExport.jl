"""
Main module for `CleanExport.jl`.

This module implements functions to run a case study, from reading and controlling the input data, to running the model and processing the results.

TO DO: - Implement input data quality checks
       - Implement inoput data visualization
       - Implement module test
       - Results processing
"""
module CleanExport

using EnergyModelsBase
using JuMP
using Requires
using TimeStructures
using YAML
using CSV
using DataFrames

const EMB = EnergyModelsBase

include("datastructures.jl")
include("typemap.jl")
include("functions.jl")
include("utils.jl")
include("casedata.jl")

function __init__()
    @require EnergyModelsInvestments="fca3f8eb-b383-437d-8e7b-aac76bb2004f" include("investmentmodels/datastructures.jl")
    @require EnergyModelsInvestments="fca3f8eb-b383-437d-8e7b-aac76bb2004f" include("investmentmodels/utils.jl")
    @require EnergyModelsInvestments="fca3f8eb-b383-437d-8e7b-aac76bb2004f" include("investmentmodels/functions.jl")
    @require EnergyModelsGeography="3f775d88-a4da-46c4-a2cc-aa9f16db6708" include("geography/datastructures.jl")
    @require EnergyModelsGeography="3f775d88-a4da-46c4-a2cc-aa9f16db6708" include("geography/typemap.jl")
    @require EnergyModelsGeography="3f775d88-a4da-46c4-a2cc-aa9f16db6708" include("geography/utils.jl")
    @require EnergyModelsGeography="3f775d88-a4da-46c4-a2cc-aa9f16db6708" include("geography/functions.jl")
    @require EnergyModelsGeography="3f775d88-a4da-46c4-a2cc-aa9f16db6708" begin
        @require EnergyModelsInvestments="fca3f8eb-b383-437d-8e7b-aac76bb2004f" include("investmentgeography/functions.jl")
    end
end

export read_resources, input_shape, timeprofile, resource_dict
end # module
