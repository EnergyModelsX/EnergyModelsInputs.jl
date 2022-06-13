module CleanExportMain

using JuMP
using TimeStructures
using EnergyModelsBase; const EMB = EnergyModelsBase
using Requires

using JSON3

include("datastructures.jl")
include("casedata.jl")
include("functions.jl")

function __init__()
    @require InvestmentModels="fca3f8eb-b383-437d-8e7b-aac76bb2004f" include("investmentmodels/datastructures.jl")
    @require InvestmentModels="fca3f8eb-b383-437d-8e7b-aac76bb2004f" include("investmentmodels/utils.jl")
    @require InvestmentModels="fca3f8eb-b383-437d-8e7b-aac76bb2004f" include("investmentmodels/functions.jl")
    @require InvestmentModels="fca3f8eb-b383-437d-8e7b-aac76bb2004f" include("investmentmodels/casedata.jl")
end

export read_resources
end # module
