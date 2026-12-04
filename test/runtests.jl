using CSV
using YAML
using DataFrames
using HiGHS
using JuMP
using SCIP
using Test

using TimeStruct
using OrderedCollections
using EnergyModelsBase
using EnergyModelsGeography
using EnergyModelsInvestments

using EnergyModelsCO2
using EnergyModelsHeat
using EnergyModelsHydrogen
using EnergyModelsRecedingHorizon
using EnergyModelsRenewableProducers

using EnergyModelsInputs

const EMInp = EnergyModelsInputs
const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const EMGExt = Base.get_extension(EMInp, :EMGExt)
const EMRHExt = Base.get_extension(EMInp, :EMRHExt)
const EMHeat = EnergyModelsHeat
const EMH2 = EnergyModelsHydrogen
const EMI = EnergyModelsInvestments
const EMRH = EnergyModelsRecedingHorizon
const EMRP = EnergyModelsRenewableProducers

datafolder = joinpath(pkgdir(EnergyModelsInputs), "test", "data")
optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)
optimizer_scip = optimizer_with_attributes(
    SCIP.Optimizer,
    "limits/gap" => 1e-4,
    MOI.Silent() => true,
)

include("utils.jl")

@testset "Input Processing" begin
    @testset "Input | Utilities" begin
        include("test_utilities.jl")
    end

    @testset "Input | Case description" begin
        include("test_casedesc.jl")
    end

    @testset "Input | Base" begin
        @testset "Standard" begin
            include("test_EMB_base.jl")
        end
        @testset "Storyline" begin
            include("test_EMB_storyline.jl")
        end
        @testset "Investments" begin
            include("test_EMB_EMI.jl")
        end
        @testset "Folder structure" begin
            include("test_EMB_folder.jl")
        end
        @testset "Receding Horizon" begin
            include("test_EMB_EMRH.jl")
        end
    end

    @testset "Input | Geography" begin
        @testset "Standard" begin
            include("test_EMG_base.jl")
        end
        @testset "Storyline" begin
            include("test_EMG_storyline.jl")
        end
        @testset "Investments" begin
            include("test_EMG_EMI.jl")
        end
        @testset "Folder structure" begin
            include("test_EMG_folder.jl")
        end
        @testset "Receding Horizon" begin
            include("test_EMG_EMRH.jl")
        end
    end

    @testset "Input | CO₂" begin
        include("test_EMCO2.jl")
    end

    @testset "Input | Heat" begin
        include("test_EMHeat.jl")
    end

    @testset "Input | Hydrogen" begin
        include("test_EMH2.jl")
    end

    @testset "Input | Renewable Producers" begin
        include("test_EMRP.jl")
    end

    @testset "Input | Examples" begin
        include("test_examples.jl")
    end
end
