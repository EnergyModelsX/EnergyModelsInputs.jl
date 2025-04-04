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
BAT_LIFE_MAP = Dict{String,Any}()

# Type Map
function __init__()
    INP.NODE_MAP["NonDisRES"] = NonDisRES
    INP.NODE_MAP["HydroStor"] = HydroStor
    INP.NODE_MAP["PumpedHydroStor"] = PumpedHydroStor

    INP.NODE_MAP["HydroReservoir"] = HydroReservoir
    INP.NODE_MAP["HydroGate"] = HydroGate
    INP.NODE_MAP["HydroGenerator"] = HydroGenerator
    INP.NODE_MAP["HydroPump"] = HydroPump

    INP.NODE_MAP["Battery"] = Battery
    INP.NODE_MAP["ReserveBattery"] = ReserveBattery

    PQ_MAP["PqPoints"] = PqPoints

    BAT_LIFE_MAP["InfLife"] = InfLife
    BAT_LIFE_MAP["CycleLife"] = CycleLife
    return
end

end
