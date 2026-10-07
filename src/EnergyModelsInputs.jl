"""
Main module for `EnergyModelsInputs.jl`.

This module implements functions to run a case study, from reading and controlling the input data, to running the model and processing the results.

TO DO: - Implement input data quality checks
       - Implement input data visualization?
"""
module EnergyModelsInputs

using EnergyModelsBase
using JuMP
using TimeStruct
using OrderedCollections
using YAML
using CSV
using DataFrames
using Distances

const EMB = EnergyModelsBase
const TS = TimeStruct

include("datastructures.jl")
include(joinpath("add_functions", "data.jl"))
include(joinpath("add_functions", "link.jl"))
include(joinpath("add_functions", "node.jl"))
include(joinpath("add_functions", "resource.jl"))
include(joinpath("create_input_functions", "data.jl"))
include(joinpath("create_input_functions", "node.jl"))
include(joinpath("create_input_functions", "link.jl"))
include(joinpath("create_input_functions", "resource.jl"))
include(joinpath("create_input_functions", "utils.jl"))
include(joinpath("create_input_functions", "functions.jl"))
include("functions.jl")
include("merge_functions.jl")
include("utils.jl")
include("storyline_utils.jl")

RESOURCE_MAP = Dict{String,Any}()
NODE_MAP = Dict{String,Any}()
LINK_MAP = Dict{String,Any}()
EXTDATA_MAP = Dict{String,Any}()
EMISSIONSDATA_MAP = Dict{String,Any}()
STORAGEBEHAVIOR_MAP = Dict{String,Any}()
STORAGEPARAMETERS_MAP = Dict{String,Any}()
ELEMENT_MAP = Dict{String,Dict}()
ELEMENT_FUN_MAP = Dict{String,Function}()
ELEMENTDESC_MAP = Dict{String,Any}()

function __init__()
    RESOURCE_MAP["ResourceCarrier"] = ResourceCarrier
    RESOURCE_MAP["ResourceEmit"] = ResourceEmit
    NODE_MAP["GenAvailability"] = GenAvailability
    NODE_MAP["RefSource"] = RefSource
    NODE_MAP["RefNetworkNode"] = RefNetworkNode
    NODE_MAP["RefStorage"] = RefStorage
    NODE_MAP["RefSink"] = RefSink
    LINK_MAP["Direct"] = Direct
    LINK_MAP["Linear"] = Linear
    EXTDATA_MAP["EmissionsData"] = EmissionsData
    EMISSIONSDATA_MAP["CaptureProcessEnergyEmissions"] = CaptureProcessEnergyEmissions
    EMISSIONSDATA_MAP["CaptureProcessEmissions"] = CaptureProcessEmissions
    EMISSIONSDATA_MAP["CaptureEnergyEmissions"] = CaptureEnergyEmissions
    EMISSIONSDATA_MAP["EmissionsProcess"] = EmissionsProcess
    EMISSIONSDATA_MAP["EmissionsEnergy"] = EmissionsEnergy
    STORAGEBEHAVIOR_MAP["AccumulatingEmissions"] = AccumulatingEmissions
    STORAGEBEHAVIOR_MAP["CyclicRepresentative"] = CyclicRepresentative
    STORAGEBEHAVIOR_MAP["CyclicStrategic"] = CyclicStrategic
    STORAGEPARAMETERS_MAP["StorCapOpex"] = StorCapOpex
    STORAGEPARAMETERS_MAP["StorCap"] = StorCap
    STORAGEPARAMETERS_MAP["StorCapOpexVar"] = StorCapOpexVar
    STORAGEPARAMETERS_MAP["StorCapOpexFixed"] = StorCapOpexFixed
    STORAGEPARAMETERS_MAP["StorOpexVar"] = StorOpexVar
    ELEMENT_MAP["Node"] = NODE_MAP
    ELEMENT_MAP["Link"] = LINK_MAP
    ELEMENT_FUN_MAP["Node"] = match_node
    ELEMENTDESC_MAP["techs"] = NodeLinkDesc
    ELEMENTDESC_MAP["links"] = NodeLinkDesc
end

export AbstractStoryline, BaseStoryline, Storyline
export BaseCase, GeoBaseCase

export setup_case, setup_case_model
export create_input_files
export time_profile, resource_dict, match_resource, create_data, get_stor_params
export data_path

export RefStoryline
end # module
