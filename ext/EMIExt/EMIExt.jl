module EMIExt

using EnergyModelsBase
using EnergyModelsInvestments
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractCaseData
using OrderedCollections
using TimeStruct
using YAML

const EMB = EnergyModelsBase
const EMI = EnergyModelsInvestments
const EMInp = EnergyModelsInputs

include(joinpath("add_functions", "data.jl"))
include(joinpath("create_input_functions", "data.jl"))
include(joinpath("create_input_functions", "utils.jl"))
include("functions.jl")
include("utils.jl")

const INVTYPE_MAP = Dict{Union{Nothing,String},Any}()
const INVMODEFIELDS_MAP = Dict{Union{Nothing,Any},Array{String}}()
const LIFEMODE_MAP = Dict{Union{Nothing,String},Any}()

function __init__()
    EMInp.EXTDATA_MAP["InvestmentData"] = SingleInvData
    EMInp.EXTDATA_MAP["StorageInvestmentData"] = StorageInvData
    INVTYPE_MAP["Binary"] = BinaryInvestment
    INVTYPE_MAP["Discrete"] = DiscreteInvestment
    INVTYPE_MAP[nothing] = ContinuousInvestment
    INVTYPE_MAP[""] = ContinuousInvestment
    INVTYPE_MAP["Continuous"] = ContinuousInvestment
    INVTYPE_MAP["SemiContinuous"] = SemiContinuousInvestment
    INVTYPE_MAP["Fixed"] = FixedInvestment
    INVTYPE_MAP["SemiContinuousOffset"] = SemiContinuousOffsetInvestment
    INVMODEFIELDS_MAP[BinaryInvestment] = ["invest_capacity_add"]
    INVMODEFIELDS_MAP[DiscreteInvestment] = ["invest_capacity_increment"]
    INVMODEFIELDS_MAP[ContinuousInvestment] =
        ["invest_capacity_min_add", "invest_capacity_max_add"]
    INVMODEFIELDS_MAP[SemiContinuousInvestment] =
        ["invest_capacity_min_add", "invest_capacity_max_add"]
    INVMODEFIELDS_MAP[FixedInvestment] = ["invest_capacity_add"]
    INVMODEFIELDS_MAP[SemiContinuousOffsetInvestment] = [
        "invest_capacity_min_add",
        "invest_capacity_max_add",
        "invest_capacity_CAPEX_offset",
    ]
    LIFEMODE_MAP[nothing] = UnlimitedLife
    LIFEMODE_MAP[""] = UnlimitedLife
    LIFEMODE_MAP["Unlimited"] = UnlimitedLife
    LIFEMODE_MAP["Study"] = StudyLife
    LIFEMODE_MAP["Period"] = PeriodLife
    LIFEMODE_MAP["Rolling"] = RollingLife
    return
end

end
