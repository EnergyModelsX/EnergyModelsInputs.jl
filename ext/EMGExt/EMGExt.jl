module EMGExt

using EnergyModelsBase
using EnergyModelsGeography
using EnergyModelsInputs
using .EnergyModelsInputs:
    AbstractCaseData, CaseData, AbstractCaseDesc, AbstractGeoInputCase
using JuMP
using TimeStruct
using YAML
using Distances
using Logging
using OrderedCollections

const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const INP = EnergyModelsInputs

include("datastructures.jl")
include(joinpath("add_functions", "area.jl"))
include(joinpath("add_functions", "mode.jl"))
include(joinpath("create_input_functions", "area.jl"))
include(joinpath("create_input_functions", "functions.jl"))
include(joinpath("create_input_functions", "mode.jl"))
include(joinpath("create_input_functions", "utils.jl"))
include("functions.jl")
include("utils.jl")

TRANSMODE_MAP = Dict{String,Any}()
AREA_MAP = Dict{String,Any}()

function __init__()
    INP.NODE_MAP["GeoAvailability"] = GeoAvailability

    TRANSMODE_MAP["RefStatic"] = RefStatic
    TRANSMODE_MAP["RefDynamic"] = RefDynamic
    TRANSMODE_MAP["PipeSimple"] = PipeSimple
    TRANSMODE_MAP["PipeLinepackSimple"] = PipeLinepackSimple

    AREA_MAP["RefArea"] = RefArea
    AREA_MAP["LimitedExchangeArea"] = LimitedExchangeArea
end

end
