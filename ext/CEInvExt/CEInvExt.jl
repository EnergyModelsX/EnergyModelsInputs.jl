module CEInvExt

using EnergyModelsBase
using EnergyModelsInvestments
using CleanExport
using TimeStruct

const EMB = EnergyModelsBase
const EMI = EnergyModelsInvestments
const CEM = CleanExport

include("datastructures.jl")
include("typemap.jl")
include("functions.jl")
include("utils.jl")

end
