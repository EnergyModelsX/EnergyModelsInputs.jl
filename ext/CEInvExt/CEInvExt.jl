module CEInvExt

using EnergyModelsBase
using EnergyModelsInvestments
using CleanExport
using TimeStruct

const EMB = EnergyModelsBase
const EMI = EnergyModelsInvestments
const CEM = CleanExport

include(joinpath("add_functions", "data.jl"))
include("functions.jl")
include("utils.jl")

INVTYPE_MAP = Dict{Union{Nothing,String},Any}()
LIFEMODE_MAP = Dict{Union{Nothing,String},Any}()
function __init__()
    CEM.EXTRADATA_MAP["InvestmentData"] = InvData
    CEM.EXTRADATA_MAP["InvestmentDataStorage"] = InvDataStorage
    CEM.EXTRADATA_MAP["InvestmentDataTransmission"] = TransInvData
    INVTYPE_MAP["BinaryInvestment"] = BinaryInvestment
    INVTYPE_MAP["Discrete"] = DiscreteInvestment
    INVTYPE_MAP[nothing] = ContinuousInvestment
    INVTYPE_MAP[""] = ContinuousInvestment
    INVTYPE_MAP["Continuous"] = ContinuousInvestment
    INVTYPE_MAP["SemiContinuous"] = SemiContinuousInvestment
    INVTYPE_MAP["FixedInvestment"] = FixedInvestment
    INVTYPE_MAP["SemiContinuousOffset"] = SemiContinuousOffsetInvestment
    LIFEMODE_MAP[nothing] = UnlimitedLife
    LIFEMODE_MAP[""] = UnlimitedLife
    LIFEMODE_MAP["Unlimitied"] = UnlimitedLife
    LIFEMODE_MAP["Study"] = StudyLife
    LIFEMODE_MAP["Period"] = PeriodLife
    LIFEMODE_MAP["Rolling"] = RollingLife
    return
end

end
