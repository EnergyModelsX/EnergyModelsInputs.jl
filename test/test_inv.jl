push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport")
push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport\\Packages")

using InvestmentModels
using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK
using Test
using JuMP

const IM=InvestmentModels
const CEM=CleanExportMain


datafolder="C:\\Users\\dimitrip\\CleanExport\\TestData"

#casedata= CaseData(scenario,types,T)
casedata= CEM.CaseData(CEM.case,CEM.storyline,CEM.read_CaseDesc(datafolder,"CaseDesc"),CEM.T,Dict("InvestmentModel"=>CEM.InvCaseData(0.05)))

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=InvestmentModels.InvestmentModel(casedata.ExtraCaseData["InvestmentModel"].r)

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m,case=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)

@test termination_status(m) == MOI.OPTIMAL

@testset "Investment Data" begin
    for i in 2:4
        @test "InvestmentModels" in keys(case[:nodes][i].Data)
    end
    @test case[:nodes][2].Data["InvestmentModels"].Capex_Cap==TimeStructures.FixedProfile(600)
    @test case[:nodes][3].Data["InvestmentModels"].Inv_mode==IM.ContinuousInvestment()
    @test case[:nodes][4].Data["InvestmentModels"].Life_mode==IM.UnlimitedLife()
end;

