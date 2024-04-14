sl = CEM.Storyline("Storyline_Test")

casedata, merge_folder =
    CEM.create_casedata_geo(datafolder, sl, "GeoCaseDesc", CEM.case, CEM.T)

modeltype = OperationalModel(
    casedata.GlobalData["Emission_Limit"],
    casedata.GlobalData["Emission_Price"],
    casedata.Products[4],
)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Geography Data" begin
    @test length(case[:areas]) == 3
    @test length(case[:nodes]) == 15
    @test length(case[:transmission]) == 3
    @test typeof(case[:areas][1]) == EMG.RefArea
    @test typeof(case[:areas][3]) == EMG.LimitedExchangeArea
    @test typeof(case[:transmission][1]) == EMG.Transmission
    @test case[:transmission][3].from == case[:areas][1] #Bergen
    @test case[:transmission][3].to == case[:areas][2] #Trondheim
    @test typeof(case[:transmission][2].modes[1]) == EMG.PipeSimple
    @test case[:transmission][2].modes[1].id == "NG_Pipeline_35MW_Oslo_Trondheim"
end;
