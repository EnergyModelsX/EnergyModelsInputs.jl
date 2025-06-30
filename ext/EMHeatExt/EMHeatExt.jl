module EMHeatExt

using EnergyModelsBase
using EnergyModelsHeat
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractInputCase, AbstractCaseData, AbstractCaseDesc
using TimeStruct
using OrderedCollections

const EMB = EnergyModelsBase
const EMHeat = EnergyModelsHeat
const INP = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))
include(joinpath("add_functions", "link.jl"))
include(joinpath("add_functions", "resource.jl"))
include(joinpath("create_input_functions", "node.jl"))
include(joinpath("create_input_functions", "link.jl"))
include(joinpath("create_input_functions", "resource.jl"))

# Type Map
function __init__()
    INP.RESOURCE_MAP["ResourceHeat"] = ResourceHeat

    INP.NODE_MAP["HeatPump"] = HeatPump
    INP.NODE_MAP["ThermalEnergyStorage"] = ThermalEnergyStorage

    INP.LINK_MAP["DHPipe"] = DHPipe
end

end
