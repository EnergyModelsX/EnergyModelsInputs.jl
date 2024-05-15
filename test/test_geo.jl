storyline = CEM.RefStoryline("Storyline_Test")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
case = CEM.BaseCase()
casedata, merge_folder =
    CEM.create_casedatageo(datafolder, storyline, "GeoCaseDesc", case, T)

modeltype = OperationalModel(
    CEM.global_data(casedata)["Emission_Limit"],
    CEM.global_data(casedata)["Emission_Price"],
    CEM.products(casedata)[4],
)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Geography Data" begin
    @test length(case[:areas]) == 3
    @test length(case[:nodes]) == 15
    @test length(case[:transmission]) == 3
    @test sum(length(case[:transmission][i].modes) for i in 1:3) == 6

    @test typeof(case[:areas][1]) == EMG.RefArea
    @test typeof(case[:areas][2]) == EMG.RefArea
    @test typeof(case[:areas][3]) == EMG.LimitedExchangeArea

    @test case[:areas][1].name == "Bergen"
    @test case[:areas][2].name == "Trondheim"
    @test case[:areas][3].name == "Oslo"

    @test case[:areas][1].lat == 5.334
    @test case[:areas][2].lat == 10.398
    @test case[:areas][3].lat == 10.751

    @test case[:areas][1].lon == 60.389
    @test case[:areas][2].lon == 63.437
    @test case[:areas][3].lon == 59.921

    @test [x.val for x ∈ case[:areas][3].limit[CEM.products(casedata)[2]].vals
    ] == [100, 100, 100, 100]
    @test [x.val for x ∈ case[:areas][3].limit[CEM.products(casedata)[3]].vals
    ] == [200, 200, 200, 200]

    @test typeof(case[:transmission][1]) == EMG.Transmission
    @test typeof(case[:transmission][2]) == EMG.Transmission
    @test typeof(case[:transmission][3]) == EMG.Transmission

    @test case[:transmission][1].from == case[:areas][3] #Oslo
    @test case[:transmission][1].to == case[:areas][1] #Bergen
    @test case[:transmission][2].from == case[:areas][3] #Oslo
    @test case[:transmission][2].to == case[:areas][2] #Trondheim
    @test case[:transmission][3].from == case[:areas][1] #Bergen
    @test case[:transmission][3].to == case[:areas][2] #Trondheim

    @test typeof(case[:transmission][1].modes[1]) == EMG.RefStatic
    @test case[:transmission][1].modes[1].id == "OverheadLine_50MW_Oslo_Bergen"
    @test case[:transmission][1].modes[1].resource == CEM.products(casedata)[2]
    @test case[:transmission][1].modes[1].trans_cap == FixedProfile(Int64(50))
    @test case[:transmission][1].modes[1].trans_loss == FixedProfile(Float64(0.05))
    @test case[:transmission][1].modes[1].opex_var == FixedProfile(Int64(0))
    @test case[:transmission][1].modes[1].opex_fixed == FixedProfile(Int64(0))
    @test case[:transmission][1].modes[1].directions == 2

    @test typeof(case[:transmission][1].modes[2]) == EMG.RefDynamic
    @test case[:transmission][1].modes[2].id == "LNG_Ship_100MW_Oslo_Bergen"
    @test case[:transmission][1].modes[2].resource == CEM.products(casedata)[3]
    @test case[:transmission][1].modes[2].trans_cap == FixedProfile(Int64(100))
    @test case[:transmission][1].modes[2].trans_loss == FixedProfile(Float64(0.05))
    @test case[:transmission][1].modes[2].opex_var == FixedProfile(Int64(0))
    @test case[:transmission][1].modes[2].opex_fixed == FixedProfile(Int64(0))
    @test case[:transmission][1].modes[2].directions == 1

    @test typeof(case[:transmission][2].modes[1]) == EMG.PipeSimple
    @test case[:transmission][2].modes[1].id == "NG_Pipeline_35MW_Oslo_Trondheim"
    @test case[:transmission][2].modes[1].inlet == CEM.products(casedata)[3]
    @test case[:transmission][2].modes[1].outlet == CEM.products(casedata)[3]
    @test case[:transmission][2].modes[1].consuming == CEM.products(casedata)[3]
    @test case[:transmission][2].modes[1].consumption_rate == FixedProfile(Float64(0.01))
    @test case[:transmission][2].modes[1].trans_cap == FixedProfile(Int64(35))
    @test case[:transmission][2].modes[1].trans_loss == FixedProfile(Float64(0.01))
    @test case[:transmission][2].modes[1].opex_var == FixedProfile(Int64(0))
    @test case[:transmission][2].modes[1].opex_fixed == FixedProfile(Int64(0))
    @test case[:transmission][2].modes[1].directions == 1

    @test typeof(case[:transmission][2].modes[2]) == EMG.PipeLinepackSimple
    @test case[:transmission][2].modes[2].id == "NG_Pipeline_Linepack_35MW_Oslo_Trondheim"
    @test case[:transmission][2].modes[2].inlet == CEM.products(casedata)[3]
    @test case[:transmission][2].modes[2].outlet == CEM.products(casedata)[3]
    @test case[:transmission][2].modes[2].consuming == CEM.products(casedata)[3]
    @test case[:transmission][2].modes[2].consumption_rate == FixedProfile(Float64(0.01))
    @test case[:transmission][2].modes[2].trans_cap == FixedProfile(Int64(0))
    @test case[:transmission][2].modes[2].trans_loss == FixedProfile(Float64(0.01))
    @test case[:transmission][2].modes[2].opex_var == FixedProfile(Int64(0))
    @test case[:transmission][2].modes[2].opex_fixed == FixedProfile(Int64(0))
    @test case[:transmission][2].modes[2].energy_share == 0.05
    @test case[:transmission][2].modes[2].directions == 1

    @test typeof(case[:transmission][3].modes[1]) == EMG.RefStatic
    @test case[:transmission][3].modes[1].id == "OverheadLine_50MW_Bergen_Trondheim"
    @test case[:transmission][3].modes[1].resource == CEM.products(casedata)[2]
    @test case[:transmission][3].modes[1].trans_cap == FixedProfile(Int64(50))
    @test case[:transmission][3].modes[1].trans_loss == FixedProfile(Float64(0.05))
    @test case[:transmission][3].modes[1].opex_var == FixedProfile(Int64(0))
    @test case[:transmission][3].modes[1].opex_fixed == FixedProfile(Int64(0))
    @test case[:transmission][3].modes[1].directions == 2

    @test typeof(case[:transmission][3].modes[2]) == EMG.RefDynamic
    @test case[:transmission][3].modes[2].id == "LNG_Ship_100MW_Bergen_Trondheim"
    @test case[:transmission][3].modes[2].resource == CEM.products(casedata)[3]
    @test case[:transmission][3].modes[2].trans_cap == FixedProfile(Int64(100))
    @test case[:transmission][3].modes[2].trans_loss == FixedProfile(Float64(0.05))
    @test case[:transmission][3].modes[2].opex_var == FixedProfile(Int64(0))
    @test case[:transmission][3].modes[2].opex_fixed == FixedProfile(Int64(0))
    @test case[:transmission][3].modes[2].directions == 1
    
end;
