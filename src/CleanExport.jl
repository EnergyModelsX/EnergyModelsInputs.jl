"""
Main module for `CleanExport.jl`.

This module implements functions to run a case study, from reading and controlling the input data, to running the model and processing the results.

TO DO: - Implement input data quality checks
       - Implement input data visualization?
"""
module CleanExport

using EnergyModelsBase
using JuMP
using TimeStruct
using YAML
using CSV
using DataFrames

const EMB = EnergyModelsBase

include("datastructures.jl")
include("functions.jl")
include("utils.jl")
include("casedata.jl")

NODE_MAP = Dict{String,Any}()
EXTRADATA_MAP = Dict{String,Any}()
function __init__()
    NODE_MAP["RefSource"] = RefSource
    NODE_MAP["RefNetworkNode"] = RefNetworkNode
    NODE_MAP["RefStorage"] = RefStorage
    NODE_MAP["RefStorageEmissions"] = RefStorageEmissions
    return NODE_MAP["RefSink"] = RefSink
end

export read_resources, input_shape, timeprofile, resource_dict
end # module
