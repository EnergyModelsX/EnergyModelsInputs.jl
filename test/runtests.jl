using CleanExportMain
using EnergyModelsBase
using HiGHS
using JuMP
using SafeTestsets
using Test
using TimeStructures

const EMB = EnergyModelsBase
const CEM = CleanExportMain

const datafolder = joinpath(pkgdir(CleanExportMain), "test", "TestData")
const optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

@safetestset "EnergyModelsBase" begin
    include("test_emb.jl")
end

@safetestset "Investments" begin
    include("test_inv.jl")
end

@safetestset "Geography" begin
   include("test_geo.jl")
end

@safetestset "Geography and Investments" begin
    include("test_geoinv.jl")
end
