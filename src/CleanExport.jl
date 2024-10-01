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
using Distances

const EMB = EnergyModelsBase

include("datastructures.jl")
include(joinpath("add_functions", "data.jl"))
include(joinpath("add_functions", "link.jl"))
include(joinpath("add_functions", "node.jl"))
include("functions.jl")
include("utils.jl")
include("storyline_utils.jl")

NODE_MAP = Dict{String,Any}()
LINK_MAP = Dict{String,Any}()
EXTRADATA_MAP = Dict{String,Any}()
EMISSIONSDATA_MAP = Dict{String,Any}()
function __init__()
    NODE_MAP["RefSource"] = RefSource
    NODE_MAP["RefNetworkNode"] = RefNetworkNode
    NODE_MAP["RefStorage"] = RefStorage
    NODE_MAP["RefStorageEmissions"] = RefStorageEmissions
    NODE_MAP["RefSink"] = RefSink
    LINK_MAP["Direct"] = Direct
    LINK_MAP["Linear"] = Linear
    EXTRADATA_MAP["EmissionsData"] = EmissionsData
    EMISSIONSDATA_MAP["CaptureProcessEnergyEmissions"] = CaptureProcessEnergyEmissions
    EMISSIONSDATA_MAP["CaptureProcessEmissions"] = CaptureProcessEmissions
    EMISSIONSDATA_MAP["CaptureEnergyEmissions"] = CaptureEnergyEmissions
    EMISSIONSDATA_MAP["EmissionsProcess"] = EmissionsProcess
    EMISSIONSDATA_MAP["EmissionsEnergy"] = EmissionsEnergy
    return
end


export AbstractStoryline, RefStoryline
export BaseCase, GeoBaseCase

export setup_case_model
export create_resources, time_profile, resource_dict, resource_match, time_profile
end # module
