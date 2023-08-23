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

casedata, products, merge_folder = CEM.create_casedata(datafolder,sl, "GeoCaseDesc", CEM.case, CEM.T)

casedata = CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(merge_folder, "GeoCaseDesc", sl),
    CEM.T,
    products,
    CEM.read_globaldata(merge_folder, products, CEM.T, sl),
    Dict("" => CEM.EmptyExtraCaseData()),
)

modeltype = EMB.OperationalModel(casedata.GlobalData["Emission_Limit"],products[4])

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Geography Data" begin
    @test length(case[:areas]) == 3
    @test length(case[:nodes]) == 15
    @test length(case[:transmission]) == 3
    @test typeof(case[:areas][1]) == GEO.RefArea
    @test typeof(case[:areas][3]) == GEO.LimitedExchangeArea
    @test typeof(case[:transmission][1]) == GEO.Transmission
    @test case[:transmission][3].From == case[:areas][1] #Bergen
    @test case[:transmission][3].To == case[:areas][2] #Trondheim
    @test typeof(case[:transmission][2].Modes[1]) == GEO.PipeSimple
    @test case[:transmission][2].Modes[1].Name == "NG_Pipeline_35MW_Oslo_Trondheim"
 
end;
