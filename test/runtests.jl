using HiGHS
using JuMP
using Test

using EnergyModelsBase
using EnergyModelsGeography
using EnergyModelsInvestments
using CleanExport
using TimeStruct

const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const EMI = EnergyModelsInvestments
const CEM = CleanExport

const datafolder = joinpath(pkgdir(CleanExport), "test", "TestData")
const optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

@testset "Input Processing" begin
    include("test_emb.jl")
    @testset "w/ Investments" begin
        include("test_inv.jl")
    end
    @testset "w/ Geography" begin
        include("test_geo.jl")
     end
    @testset "w/ Geography and Investments" begin
        include("test_geoinv.jl")
    end
end;