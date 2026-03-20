module EMHeatExt

using EnergyModelsBase
using EnergyModelsHeat
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractInputCase, AbstractCaseData, AbstractCaseDesc
using TimeStruct
using OrderedCollections

const EMB = EnergyModelsBase
const EMHeat = EnergyModelsHeat
const EMInp = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))
include(joinpath("add_functions", "link.jl"))
include(joinpath("add_functions", "resource.jl"))
include(joinpath("create_input_functions", "node.jl"))
include(joinpath("create_input_functions", "link.jl"))
include(joinpath("create_input_functions", "resource.jl"))

# Type Map
function __init__()
    EMInp.RESOURCE_MAP["ResourceHeat"] = ResourceHeat

    EMInp.NODE_MAP["HeatPump"] = HeatPump
    EMInp.NODE_MAP["ThermalEnergyStorage"] = ThermalEnergyStorage
    EMInp.NODE_MAP["BoundRateTES"] = BoundRateTES

    EMInp.LINK_MAP["DHPipe"] = DHPipe
end

end
