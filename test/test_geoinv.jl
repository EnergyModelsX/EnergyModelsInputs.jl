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
casedata= CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(datafolder,"GeoCaseDesc",sl),
    CEM.T,
    Dict("" => CEM.EmptyExtraCaseData()),
)

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=InvestmentModels.InvestmentModel()

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m,case=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Inv Geography Data" begin
    @test "InvestmentModels" in keys(case[:transmission][3].Data)
    @test EMB.EmptyData() == collect(values(case[:transmission][3].Data["InvestmentModels"]))[2]
    @test collect(values(case[:transmission][3].Data["InvestmentModels"]))[1].Trans_min_add.vals == 20
    @test collect(values(case[:transmission][3].Data["InvestmentModels"]))[1].Trans_start == 0
    @test collect(values(case[:transmission][3].Data["InvestmentModels"]))[1].Inv_mode == IM.IntegerInvestment()
 
end;