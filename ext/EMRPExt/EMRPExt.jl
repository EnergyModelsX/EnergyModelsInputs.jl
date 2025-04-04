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

PQ_MAP = Dict{String,Any}()

# Type Map
function __init__()
    INP.NODE_MAP["NonDisRES"] = NonDisRES
    INP.NODE_MAP["HydroStor"] = HydroStor
    INP.NODE_MAP["PumpedHydroStor"] = PumpedHydroStor

    INP.NODE_MAP["HydroReservoir"] = HydroReservoir
    INP.NODE_MAP["HydroGate"] = HydroGate
    INP.NODE_MAP["HydroGenerator"] = HydroGenerator
    INP.NODE_MAP["HydroPump"] = HydroPump

    PQ_MAP["PqPoints"] = PqPoints
    return
end

end
