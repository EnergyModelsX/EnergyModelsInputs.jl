module EMRHExt

using EnergyModelsBase
using EnergyModelsRecedingHorizon
using .EnergyModelsRecedingHorizon: RecHorEnergyModel
using EnergyModelsInputs
using .EnergyModelsInputs:
    AbstractCaseData, CaseData, AbstractCaseDesc, FVCaseDesc, AbstractElementDesc,
    ElementCaseDesc, NodeLinkDesc, case_desc
using TimeStruct

using CSV
using DataFrames
using OrderedCollections
using YAML

const EMB = EnergyModelsBase
const EMInp = EnergyModelsInputs
const EMRH = EnergyModelsRecedingHorizon

include("datastructures.jl")
include(joinpath("add_functions", "data.jl"))
include(joinpath("add_functions", "future_values.jl"))
include("functions.jl")

FUTURE_VALUE_MAP = Dict{String,Any}()

function __init__()
    EMInp.EXTDATA_MAP["InitialData"] = InitData
    EMInp.STORAGEBEHAVIOR_MAP["RecedingAccumulating"] = RecedingAccumulating

    FUTURE_VALUE_MAP["TypeFutureValue"] = TypeFutureValue
    FUTURE_VALUE_MAP["StorageValueCuts"] = StorageValueCuts

    EMInp.ELEMENTDESC_MAP["future_values"] = FutureValueDesc
end

end
