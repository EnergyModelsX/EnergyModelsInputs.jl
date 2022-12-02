import ..EMB
import ..CEM
import ..MOI
import ..termination_status
import ..datafolder
import ..optimizer

using EnergyModelsGeography
const GEO = EnergyModelsGeography

#casedata= CaseData(scenario,types,T)
sl = CEM.Storyline("Storyline_Test")
casedata = CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(datafolder, "GeoCaseDesc", sl),
    CEM.T,
    Dict("" => CEM.EmptyExtraCaseData()),
)

modeltype = EMB.OperationalModel()

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m, case = CEM.run_model(modeltype, optimizer, datafolder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Geography Data" begin
    @test length(case[:areas]) == 3
    @test length(case[:nodes]) == 15
    @test length(case[:transmission]) == 3
    @test typeof(case[:areas][1]) == GEO.Area
    @test typeof(case[:transmission][1]) == GEO.Transmission
    @test case[:transmission][3].From == case[:areas][1] #Bergen
    @test case[:transmission][3].To == case[:areas][3] #Trondheim
    @test typeof(case[:transmission][2].Modes[1]) == GEO.PipelineMode
    @test case[:transmission][2].Modes[1].Name == "NG_Pipeline_35MW"
 
end;
