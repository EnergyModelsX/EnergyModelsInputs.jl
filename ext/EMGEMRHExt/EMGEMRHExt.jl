module EMGEMRHExt

using EnergyModelsBase
using EnergyModelsRecedingHorizon
using EnergyModelsGeography
using EnergyModelsInputs
using .EnergyModelsInputs: CaseData, case_desc
using TimeStruct
using OrderedCollections
using YAML

const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const EMInp = EnergyModelsInputs
const EMRH = EnergyModelsRecedingHorizon
const EMGExt = Base.get_extension(EMInp, :EMGExt)
const EMRHExt = Base.get_extension(EMInp, :EMRHExt)

include("functions.jl")

function __init__()
    EMRHExt.ELEMENT_MAP["Area"] = EMGExt.AREA_MAP
    EMRHExt.ELEMENT_MAP["TransmisssionMode"] = EMGExt.TRANSMODE_MAP

    EMRHExt.ELEMENT_FUN_MAP["Area"] = EMGExt.match_area
    EMRHExt.ELEMENT_FUN_MAP["TransmisssionMode"] = EMGExt.match_mode
end

end
