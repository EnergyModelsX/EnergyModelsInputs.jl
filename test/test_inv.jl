using InvestmentModels
using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK
using Test
using JuMP

const IM = InvestmentModels
const CEM = CleanExportMain


datafolder = joinpath(pkgdir(CleanExportMain), "test", "TestData")

#casedata= CaseData(scenario,types,T)
sl = CEM.Storyline("Storyline_Test")
casedata = CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(datafolder, "CaseDesc", sl),
    CEM.T,
    Dict("" => CEM.EmptyExtraCaseData()),
)

#modeltype=EnergyModelsBase.OperationalModel()
modeltype = InvestmentModels.InvestmentModel()

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m, case = CEM.run_model(modeltype, GLPK.Optimizer, datafolder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Investment Data" begin
    for i in 2:4
        @test "InvestmentModels" in keys(case[:nodes][i].Data)
    end
    @test case[:nodes][2].Data["InvestmentModels"].Capex_Cap == TimeStructures.FixedProfile(600)
    @test case[:nodes][3].Data["InvestmentModels"].Inv_mode == IM.ContinuousInvestment()
    @test case[:nodes][4].Data["InvestmentModels"].Life_mode == IM.UnlimitedLife()
end;

