module CEInvExt

using EnergyModelsBase
using EnergyModelsInvestments
using CleanExport
using TimeStruct

const EMB = EnergyModelsBase
const EMI = EnergyModelsInvestments
const CEM = CleanExport

include("datastructures.jl")
include("functions.jl")
include("utils.jl")

INVTYPE_MAP = Dict{Union{Nothing,String},Any}()
LIFEMODE_MAP = Dict{Union{Nothing,String},Any}()
function __init__()
    CEM.EXTRADATA_MAP["InvestmentData"] = InvData
    CEM.EXTRADATA_MAP["InvestmentDataStorage"] = InvDataStorage
    CEM.EXTRADATA_MAP["InvestmentDataTransmission"] = TransInvData
    INVTYPE_MAP["BinaryInvestment"] = BinaryInvestment
    INVTYPE_MAP["DiscreteInvestment"] = DiscreteInvestment
    INVTYPE_MAP[nothing] = ContinuousInvestment
    INVTYPE_MAP[""] = ContinuousInvestment
    INVTYPE_MAP["ContinuousInvestment"] = ContinuousInvestment
    INVTYPE_MAP["SemiContinuousInvestment"] = SemiContinuousInvestment
    INVTYPE_MAP["FixedInvestment"] = FixedInvestment
    INVTYPE_MAP["SemiContinuousOffsetInvestment"] = SemiContinuousOffsetInvestment
    LIFEMODE_MAP[nothing] = UnlimitedLife
    LIFEMODE_MAP[""] = UnlimitedLife
    LIFEMODE_MAP["UnlimitedLife"] = UnlimitedLife
    LIFEMODE_MAP["StudyLife"] = StudyLife
    LIFEMODE_MAP["PeriodLife"] = PeriodLife
    LIFEMODE_MAP["RollingLife"] = RollingLife
    return
end

end
