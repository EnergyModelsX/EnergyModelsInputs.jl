module EMH2Ext

using EnergyModelsBase
using EnergyModelsHydrogen
using EnergyModelsInputs
using TimeStruct

const EMB = EnergyModelsBase
const EMH2 = EnergyModelsHydrogen
const INP = EnergyModelsInputs

# Include
include(joinpath("add_functions", "node.jl"))

LOAD_MAP = Dict{String,Any}()
RAMP_MAP = Dict{String,Any}()

# Type Map
function __init__()
    LOAD_MAP["LoadLimits"] = LoadLimits

    INP.NODE_MAP["SimpleElectrolyzer"] = SimpleElectrolyzer
    INP.NODE_MAP["Electrolyzer"] = Electrolyzer
    INP.NODE_MAP["SimpleHydrogenStorage"] = SimpleHydrogenStorage
    INP.NODE_MAP["HydrogenStorage"] = HydrogenStorage
end

end
