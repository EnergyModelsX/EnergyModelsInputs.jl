module CEGeoExt

using EnergyModelsBase
using EnergyModelsGeography
using CleanExport
using JuMP
using TimeStruct
using YAML

const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const CEM = CleanExport

include("datastructures.jl")
include("functions.jl")
include("utils.jl")

TRANSMODE_MAP = Dict{String,Any}()
AREA_MAP = Dict{String,Any}()
function __init__()
    TRANSMODE_MAP["RefStatic"] = RefStatic
    TRANSMODE_MAP["RefDynamic"] = RefDynamic
    TRANSMODE_MAP["PipeMode"] = PipeSimple
    AREA_MAP["RefArea"] = RefArea
    return AREA_MAP["LimitedExchangeArea"] = LimitedExchangeArea
end

end
