module EMCO2Ext

using EnergyModelsBase
using EnergyModelsCO2
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractCaseData
using TimeStruct
using OrderedCollections

const EMB = EnergyModelsBase
const EMCO2 = EnergyModelsCO2
const INP = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))
include(joinpath("add_functions", "data.jl"))
include(joinpath("create_input_functions", "node.jl"))

# Type Map
function __init__()
    INP.NODE_MAP["CO2Source"] = CO2Source
    INP.NODE_MAP["CO2Storage"] = CO2Storage
    INP.NODE_MAP["RefNetworkNodeRetrofit"] = RefNetworkNodeRetrofit
    INP.NODE_MAP["CCSRetroFit"] = CCSRetroFit
    INP.EMISSIONSDATA_MAP["CaptureFlueGas"] = CaptureFlueGas
end

end
