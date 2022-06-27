push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport")
push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport\\Packages")

using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK
using Test
using JuMP

const CEM=CleanExportMain
const EMB=EnergyModelsBase


datafolder="C:\\Users\\dimitrip\\CleanExport\\TestData"

#casedata= CaseData(scenario,types,T)
casedata= CEM.CaseData(CEM.case,CEM.Storyline("Storyline_Test"),CEM.read_CaseDesc(datafolder,"CaseDesc"),CEM.T,Dict(""=> CEM.EmptyExtraCaseData()))

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=EMB.OperationalModel()

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m,case=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)

@test termination_status(m) == MOI.OPTIMAL

@testset "Reading Data" begin
    @test typeof(case[:nodes][2])==EMB.RefSource
    @test typeof(case[:nodes][3])==EMB.RefGeneration
    @test typeof(case[:nodes][4])==EMB.RefGeneration
    @test typeof(case[:nodes][5])==EMB.RefSink
    @test case[:nodes][2].Cap==TimeStructures.FixedProfile(Int(1e12))
    @test case[:nodes][3].Opex_var==TimeStructures.FixedProfile(5.5)
    #@test case[:nodes][4].Cap==TimeStructures.StrategicFixedProfile([10,15,20,30])
    @test sum(case[:nodes][4].Cap[t] == TimeStructures.StrategicFixedProfile([10, 15, 20, 30])[t] for t in case[:T]) == length(case[:T])
    @test case[:nodes][5].Penalty[:Surplus].vals==20
    @test :NG ∈ [x.id for x in keys(case[:global_data].Emission_limit)]
    @test :CO2 ∈ [x.id for x in keys(case[:global_data].Emission_limit)]
    @test Int(1e6) ∈ [x.vals for x in values(case[:global_data].Emission_limit)]
    @test [450,400,350,300] ∈ [x.vals for x in values(case[:global_data].Emission_limit)]
end;
