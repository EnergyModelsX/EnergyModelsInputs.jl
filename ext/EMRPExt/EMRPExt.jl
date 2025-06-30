module EMRPExt

using EnergyModelsBase
using EnergyModelsRenewableProducers
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractCaseData
using TimeStruct
using OrderedCollections

const EMB = EnergyModelsBase
const EMRP = EnergyModelsRenewableProducers
const INP = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))
include(joinpath("add_functions", "data.jl"))
include(joinpath("create_input_functions", "node.jl"))
include(joinpath("create_input_functions", "data.jl"))

PQ_MAP = Dict{String,Any}()
BAT_LIFE_MAP = Dict{String,Any}()
SCHEDULE_MAP = Dict{String,Any}()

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

    INP.EXTRADATA_MAP["ScheduleConstraint"] = ScheduleConstraint

    PQ_MAP["PqPoints"] = PqPoints

    BAT_LIFE_MAP["InfLife"] = InfLife
    BAT_LIFE_MAP["CycleLife"] = CycleLife

    SCHEDULE_MAP["MinSchedule"] = MinSchedule
    SCHEDULE_MAP["MaxSchedule"] = MaxSchedule
    SCHEDULE_MAP["EqualSchedule"] = EqualSchedule
end

end
