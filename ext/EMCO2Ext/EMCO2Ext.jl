module EMCO2Ext

using EnergyModelsBase
using EnergyModelsCO2
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractCaseData
using TimeStruct
using OrderedCollections

const EMB = EnergyModelsBase
const EMCO2 = EnergyModelsCO2
const EMInp = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))
include(joinpath("add_functions", "data.jl"))
include(joinpath("create_input_functions", "node.jl"))

# Type Map
function __init__()
    EMInp.NODE_MAP["CO2Source"] = CO2Source
    EMInp.NODE_MAP["CO2Storage"] = CO2Storage
    EMInp.NODE_MAP["RefNetworkNodeRetrofit"] = RefNetworkNodeRetrofit
    EMInp.NODE_MAP["CCSRetroFit"] = CCSRetroFit
    EMInp.EMISSIONSDATA_MAP["CaptureFlueGas"] = CaptureFlueGas
    EMInp.STORAGEBEHAVIOR_MAP["AccumulatingStrategic"] = EMCO2.AccumulatingStrategic
end

end
