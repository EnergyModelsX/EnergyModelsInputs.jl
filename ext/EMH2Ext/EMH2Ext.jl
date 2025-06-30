module EMH2Ext

using EnergyModelsBase
using EnergyModelsHydrogen
using EnergyModelsInputs
using .EnergyModelsInputs: AbstractCaseData
using TimeStruct
using OrderedCollections

const EMB = EnergyModelsBase
const EMH2 = EnergyModelsHydrogen
const INP = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))
include(joinpath("create_input_functions", "node.jl"))

LOAD_MAP = Dict{String,Any}()
RAMP_MAP = Dict{String,Any}()

# Type Map
function __init__()
    LOAD_MAP["LoadLimits"] = LoadLimits

    INP.NODE_MAP["SimpleElectrolyzer"] = SimpleElectrolyzer
    INP.NODE_MAP["Electrolyzer"] = Electrolyzer
    INP.NODE_MAP["SimpleHydrogenStorage"] = SimpleHydrogenStorage
    INP.NODE_MAP["HydrogenStorage"] = HydrogenStorage
    INP.NODE_MAP["Reformer"] = Reformer

    RAMP_MAP["RampBi"] = RampBi
    RAMP_MAP["RampUp"] = RampUp
    RAMP_MAP["RampDown"] = RampDown
    RAMP_MAP["RampNone"] = RampNone
end

end
