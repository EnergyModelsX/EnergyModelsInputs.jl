using InvestmentModels
using Geography
using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK
using Test
using JuMP

const EMB = EnergyModelsBase
const IM = InvestmentModels
const CEM = CleanExportMain
const GEO = Geography


datafolder = joinpath(pkgdir(CleanExportMain), "test", "TestData")

#casedata= CaseData(scenario,types,T)
sl = CEM.Storyline("Storyline_Test")
casedata = CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(datafolder,"GeoCaseDesc",sl),
    CEM.T,
    Dict("" => CEM.EmptyExtraCaseData()),
)

#modeltype=EnergyModelsBase.OperationalModel()
modeltype = InvestmentModels.InvestmentModel()

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m, case = CEM.run_model(modeltype, GLPK.Optimizer, datafolder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

# Identify the TransmissionModes



@testset "Inv Geography Data" begin
    @test "InvestmentModels" in keys(case[:transmission][3].Data)
    for k ∈ case[:transmission][3].Modes
        if k.Name == "OverheadLine_50MW"
            @test EMB.EmptyData() == case[:transmission][3].Data["InvestmentModels"][k]

        elseif k.Name == "LNG_Ship_100MW"
            @test case[:transmission][3].Data["InvestmentModels"][k].Trans_min_add.vals == 20
            @test case[:transmission][3].Data["InvestmentModels"][k].Trans_start == 0
            @test case[:transmission][3].Data["InvestmentModels"][k].Inv_mode == IM.IntegerInvestment()
            
        end
    end
end;