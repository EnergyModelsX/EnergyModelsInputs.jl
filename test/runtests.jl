using HiGHS
using JuMP
using SCIP
using Test

using EnergyModelsBase
using EnergyModelsGeography
using EnergyModelsHeat
using EnergyModelsHydrogen
using EnergyModelsInvestments
using EnergyModelsRenewableProducers
using EnergyModelsCO2
using EnergyModelsInputs
using TimeStruct

const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const EMHeat = EnergyModelsHeat
const EMH2 = EnergyModelsHydrogen
const EMI = EnergyModelsInvestments
const EMRP = EnergyModelsRenewableProducers

const datafolder = joinpath(pkgdir(EnergyModelsInputs), "test", "TestData")
const optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)
const optimizer_scip = optimizer_with_attributes(
    SCIP.Optimizer,
    "limits/gap" => 1e-4,
    MOI.Silent() => true,
)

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
    @testset "w/ Storyline base" begin
        include("test_storyline_base.jl")
    end
    @testset "w/ Storyline geography" begin
        include("test_storyline_geo.jl")
    end
    @testset "w/ Renewable Producers" begin
        include("test_EMRP.jl")
    end
    @testset "w/ CO₂" begin
        include("test_EMCO2.jl")
    end
    @testset "w/ Hydrogen" begin
        include("test_EMH2.jl")
    end
    @testset "w/ Heat" begin
        include("test_EMHeat.jl")
    end
end;
