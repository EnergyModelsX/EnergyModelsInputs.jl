module CEGeoInvExt

using EnergyModelsBase
using EnergyModelsGeography
using EnergyModelsInvestments
using CleanExport
using TimeStruct

const EMB = EnergyModelsBase
const EMI = EnergyModelsInvestments
const EMG = EnergyModelsGeography
const CEM = CleanExport
const CEI = Base.get_extension(CleanExport, :CEInvExt)

include(joinpath("add_functions", "data.jl"))

end
