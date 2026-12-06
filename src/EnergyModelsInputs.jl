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

const RESOURCE_MAP = Dict{String,Any}()
const NODE_MAP = Dict{String,Any}()
const LINK_MAP = Dict{String,Any}()
const EXTDATA_MAP = Dict{String,Any}()
const EMISSIONSDATA_MAP = Dict{String,Any}()
const STORAGEBEHAVIOR_MAP = Dict{String,Any}()
const STORAGEPARAMETERS_MAP = Dict{String,Any}()
const ELEMENT_MAP = Dict{String,Type{<:EMB.AbstractElement}}()
const ELEMENTDESC_MAP = Dict{String,Any}()
const PROFILE_MAP = Dict{String,Type{<:TimeProfile}}(
    "operational" => OperationalProfile,
    "partition" => PartitionProfile,
    "strategic" => StrategicProfile,
    "representative" => RepresentativeProfile,
    "scenario" => ScenarioProfile,
    "strategic_stochastic" => StrategicStochasticProfile,
)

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
    ELEMENT_MAP["Node"] = EMB.Node
    ELEMENT_MAP["Link"] = Link
    ELEMENTDESC_MAP["techs"] = NodeLinkDesc
    ELEMENTDESC_MAP["links"] = NodeLinkDesc
end

export AbstractStoryline, BaseStoryline, Storyline
export BaseCase, GeoBaseCase

export setup_case, setup_case_model
export create_input_files
export time_profile, resource_dict, match_resource, match_node, create_data, get_stor_params
export data_path

export RefStoryline
end # module
