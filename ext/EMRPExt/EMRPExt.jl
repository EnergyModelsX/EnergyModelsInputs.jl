module EMRPExt

using EnergyModelsBase
using EnergyModelsRenewableProducers
using EnergyModelsInputs
using TimeStruct

const EMB = EnergyModelsBase
const EMRP = EnergyModelsRenewableProducers
const INP = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))

# Type Map
function __init__()
    INP.NODE_MAP["NonDisRES"] = NonDisRES
    INP.NODE_MAP["HydroStor"] = HydroStor
    INP.NODE_MAP["PumpedHydroStor"] = PumpedHydroStor
    return
end

end
