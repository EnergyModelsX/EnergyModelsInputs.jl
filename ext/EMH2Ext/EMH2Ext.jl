module EMH2Ext

using EnergyModelsBase
using EnergyModelsHydrogen
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractCaseData
using TimeStruct
using OrderedCollections

const EMB = EnergyModelsBase
const EMH2 = EnergyModelsHydrogen
const EMInp = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))
include(joinpath("create_input_functions", "node.jl"))

const LOAD_MAP = Dict{String,Any}()
const RAMP_MAP = Dict{String,Any}()

# Type Map
function __init__()
    LOAD_MAP["LoadLimits"] = LoadLimits

    EMInp.NODE_MAP["SimpleElectrolyzer"] = SimpleElectrolyzer
    EMInp.NODE_MAP["Electrolyzer"] = Electrolyzer
    EMInp.NODE_MAP["SimpleHydrogenStorage"] = SimpleHydrogenStorage
    EMInp.NODE_MAP["HydrogenStorage"] = HydrogenStorage
    EMInp.NODE_MAP["Reformer"] = Reformer

    RAMP_MAP["RampBi"] = RampBi
    RAMP_MAP["RampUp"] = RampUp
    RAMP_MAP["RampDown"] = RampDown
    RAMP_MAP["RampNone"] = RampNone
end

end
