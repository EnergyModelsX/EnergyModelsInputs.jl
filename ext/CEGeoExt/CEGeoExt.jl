module CEGeoExt

using EnergyModelsBase
using EnergyModelsGeography
using CleanExport
using JuMP
using Requires
using TimeStruct
using YAML
using CSV
using DataFrames

const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const CEM = CleanExport

include("datastructures.jl")
include("typemap.jl")
include("functions.jl")
include("utils.jl")

end