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

end
