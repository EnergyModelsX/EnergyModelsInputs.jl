push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport")
push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport\\Packages")

using Geography
using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK
using Test
using JuMP

const GEO=Geography
const CEM=CleanExportMain


datafolder="C:\\Users\\dimitrip\\CleanExport\\TestData"

#casedata= CaseData(scenario,types,T)
casedata= CEM.CaseData(CEM.case,CEM.Storyline("Storyline_Test"),CEM.read_CaseDesc(datafolder,"GeoCaseDesc"),CEM.T,Dict(""=> CEM.EmptyExtraCaseData()))

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=EnergyModelsBase.OperationalModel()

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m,case=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)

@test termination_status(m) == MOI.OPTIMAL

@testset "Geography Data" begin
    @test length(case[:areas])==3
    @test length(case[:nodes])==15
    @test length(case[:transmission])==3
    @test typeof(case[:areas][1])==GEO.Area
    @test typeof(case[:transmission][1])==GEO.Transmission
    @test case[:transmission][3].From==case[:areas][1] #Bergen
    @test case[:transmission][3].To==case[:areas][3] #Trondheim
    @test typeof(case[:transmission][2].Modes[1]) == GEO.PipelineMode
    @test case[:transmission][2].Modes[1].Name == "NG_Pipeline_35MW"
 
end;
