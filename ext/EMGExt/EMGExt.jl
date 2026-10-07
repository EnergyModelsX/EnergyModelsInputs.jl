module EMGExt

using EnergyModelsBase
using EnergyModelsGeography
using EnergyModelsInputs
using .EnergyModelsInputs:
    AbstractCaseData, CaseData, AbstractCaseDesc, AbstractGeoInputCase,
    AbstractElementDesc, ElementCaseDesc, NodeLinkDesc
using JuMP
using TimeStruct
using YAML
using Distances
using OrderedCollections

const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const EMInp = EnergyModelsInputs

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
    EMInp.NODE_MAP["GeoAvailability"] = GeoAvailability

    TRANSMODE_MAP["RefStatic"] = RefStatic
    TRANSMODE_MAP["RefDynamic"] = RefDynamic
    TRANSMODE_MAP["PipeSimple"] = PipeSimple
    TRANSMODE_MAP["PipeLinepackSimple"] = PipeLinepackSimple

    AREA_MAP["RefArea"] = RefArea
    AREA_MAP["LimitedExchangeArea"] = LimitedExchangeArea

    EMInp.ELEMENT_MAP["Area"] = AREA_MAP
    EMInp.ELEMENT_MAP["TransmissionMode"] = TRANSMODE_MAP
    EMInp.ELEMENT_FUN_MAP["Area"] = match_area
    EMInp.ELEMENT_FUN_MAP["TransmissionMode"] = match_mode

    EMInp.ELEMENTDESC_MAP["areas"] = AreaTransDesc
    EMInp.ELEMENTDESC_MAP["transmissions"] = AreaTransDesc
end

end
