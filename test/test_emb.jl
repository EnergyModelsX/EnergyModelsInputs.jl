storyline = CEM.RefStoryline("Storyline_Test")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
case = CEM.BaseCase()
casedata, merge_folder = CEM.create_casedata(datafolder, storyline, "CaseDesc", case, T)

modeltype = OperationalModel(
    CEM.global_data(casedata)["Emission_Limit"],
    CEM.global_data(casedata)["Emission_Price"],
    CEM.products(casedata)[4],
)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Reading Data" begin
    # General tests of proper type attribution
    @test typeof(case[:nodes][2]) == RefSource
    @test typeof(case[:nodes][3]) == RefNetworkNode
    @test typeof(case[:nodes][4]) == RefNetworkNode
    @test typeof(case[:nodes][5]) == RefSink

    # Tests for correct data transformation
    @test case[:nodes][2].cap == FixedProfile(Float64(1e12))
    @test case[:nodes][3].opex_var == FixedProfile(5.5)
    #@test case[:nodes][4].Cap==StrategicFixedProfile([10,15,20,30])
    @test sum(
        case[:nodes][4].cap[t] == StrategicProfile([10, 15, 20, 30])[t] for t ∈ case[:T]
    ) == length(case[:T])
    @test case[:nodes][5].penalty[:surplus].val == 20
    @test "NG" ∈ [x.id for x ∈ keys(case[:global_data]["Emission_Limit"])]
    @test "CO2" ∈ [x.id for x ∈ keys(case[:global_data]["Emission_Limit"])]
    @test case[:global_data]["Emission_Limit"][CEM.products(casedata)[3]].val == Int(1e6)
    @test [
        x.val for x ∈ case[:global_data]["Emission_Limit"][CEM.products(casedata)[4]].vals
    ] == [450, 400, 350, 300]

    for i ∈ 3:4
        @test !isempty(filter(x -> isa(x, EmissionsData), case[:nodes][i].data))
    end
    @test filter(x -> isa(x, EmissionsData), case[:nodes][3].data)[1].co2_capture == 0.9
    @test isa((filter(x -> isa(x, EmissionsData), case[:nodes][3].data)[1]), CaptureEnergyEmissions)
    @test isa((filter(x -> isa(x, EmissionsData), case[:nodes][4].data)[1]), EmissionsEnergy)
end;
