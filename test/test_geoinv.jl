push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport")
push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport\\Packages")

using InvestmentModels
using Geography
using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK
using Test
using JuMP

const EMB=EnergyModelsBase
const IM=InvestmentModels
const CEM=CleanExportMain
const GEO=Geography


datafolder="C:\\Users\\dimitrip\\CleanExport\\TestData"

#casedata= CaseData(scenario,types,T)
casedata= CEM.CaseData(CEM.case,CEM.storyline,CEM.read_CaseDesc(datafolder,"GeoCaseDesc"),CEM.T,Dict("InvestmentModel"=>CEM.InvCaseData(0.05)))

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=InvestmentModels.InvestmentModel(casedata.ExtraCaseData["InvestmentModel"].r)

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m,case=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)

@test termination_status(m) == MOI.OPTIMAL

@testset "Inv Geography Data" begin
    @test "InvestmentModels" in keys(case[:transmission][3].Data)
    @test EMB.EmptyData() == collect(values(case[:transmission][3].Data["InvestmentModels"]))[2]
    @test collect(values(case[:transmission][3].Data["InvestmentModels"]))[1].Trans_min_add.vals ==20
    @test collect(values(case[:transmission][3].Data["InvestmentModels"]))[1].Trans_start ==0
    @test collect(values(case[:transmission][3].Data["InvestmentModels"]))[1].Inv_mode ==IM.IntegerInvestment()
 
end;