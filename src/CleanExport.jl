"""
Main module for `CleanExport.jl`.

This module implements functions to run a case study, from reading and controlling the input data, to running the model and processing the results.

TO DO: - Implement input data quality checks
       - Implement input data visualization?
"""
module CleanExport

using EnergyModelsBase
using JuMP
using Requires
using TimeStruct
using YAML
using CSV
using DataFrames

const EMB = EnergyModelsBase

include("datastructures.jl")
include("typemap.jl")
include("functions.jl")
include("utils.jl")
include("casedata.jl")


export read_resources, input_shape, timeprofile, resource_dict
end # module
