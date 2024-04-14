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

function __init__()
    CEM.EXTRADATA_MAP["InvestmentData"] = InvData
    CEM.EXTRADATA_MAP["InvestmentDataStorage"] = InvDataStorage
    return CEM.EXTRADATA_MAP["InvestmentDataTransmission"] = TransInvData
end

end
