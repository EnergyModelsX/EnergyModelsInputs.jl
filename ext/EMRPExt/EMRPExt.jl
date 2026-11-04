module EMRPExt

using EnergyModelsBase
using EnergyModelsRenewableProducers
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractCaseData
using TimeStruct
using OrderedCollections

const EMB = EnergyModelsBase
const EMRP = EnergyModelsRenewableProducers
const EMInp = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))
include(joinpath("add_functions", "data.jl"))
include(joinpath("create_input_functions", "node.jl"))
include(joinpath("create_input_functions", "data.jl"))

const PQ_MAP = Dict{String,Any}()
const BAT_LIFE_MAP = Dict{String,Any}()

# Type Map
function __init__()
    EMInp.NODE_MAP["NonDisRES"] = NonDisRES
    EMInp.NODE_MAP["HydroStor"] = HydroStor
    EMInp.NODE_MAP["PumpedHydroStor"] = PumpedHydroStor

    EMInp.NODE_MAP["HydroReservoir"] = HydroReservoir
    EMInp.NODE_MAP["HydroGate"] = HydroGate
    EMInp.NODE_MAP["HydroGenerator"] = HydroGenerator
    EMInp.NODE_MAP["HydroPump"] = HydroPump

    EMInp.NODE_MAP["Battery"] = Battery
    EMInp.NODE_MAP["ReserveBattery"] = ReserveBattery

    EMInp.EXTDATA_MAP["MinSchedule"] = MinSchedule
    EMInp.EXTDATA_MAP["MaxSchedule"] = MaxSchedule
    EMInp.EXTDATA_MAP["EqualSchedule"] = EqualSchedule

    PQ_MAP["PqPoints"] = PqPoints

    BAT_LIFE_MAP["InfLife"] = InfLife
    BAT_LIFE_MAP["CycleLife"] = CycleLife
end

end
