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
    # test of the resources
    @test CEM.products(casedata)[1].id == "Coal"
    @test CEM.products(casedata)[2].id == "Power"
    @test CEM.products(casedata)[3].id == "NG"
    @test CEM.products(casedata)[4].id == "CO2"
    @test CEM.products(casedata)[1] isa ResourceCarrier
    @test CEM.products(casedata)[2] isa ResourceCarrier
    @test CEM.products(casedata)[3] isa ResourceEmit
    @test CEM.products(casedata)[4] isa ResourceEmit

    # General tests of proper type attribution
    @test case[:nodes][2] isa RefSource
    @test case[:nodes][3] isa RefNetworkNode
    @test case[:nodes][4] isa RefNetworkNode
    @test case[:nodes][5] isa RefSink
    @test case[:nodes][6] isa RefStorage

    # Check data transformation and values in nodes
    @test case[:nodes][2].cap == FixedProfile(Float64(1e12))
    @test case[:nodes][2].opex_var == FixedProfile(Int64(30))
    @test case[:nodes][2].opex_fixed == FixedProfile(Int64(0))
    @test case[:nodes][2].output == Dict(CEM.products(casedata)[3] => 1)

    @test case[:nodes][3].cap == FixedProfile(Int64(25))
    @test case[:nodes][3].opex_var == FixedProfile(5.5)
    @test case[:nodes][3].opex_fixed == FixedProfile(0.5)
    @test case[:nodes][3].input == Dict(CEM.products(casedata)[3] => 2)
    @test case[:nodes][3].output == Dict(CEM.products(casedata)[2] => 1,
                                        CEM.products(casedata)[4] => 1)
    
    @test sum(
        case[:nodes][4].cap[t] == StrategicProfile([10, 15, 20, 30])[t] for t ∈ case[:T]
    ) == length(case[:T])
    @test case[:nodes][4].opex_var == FixedProfile(5.5)
    @test case[:nodes][4].opex_fixed == FixedProfile(0)
    @test case[:nodes][4].input == Dict(CEM.products(casedata)[3] => 1.5)
    @test case[:nodes][4].output == Dict(CEM.products(casedata)[2] => 1,
                                        CEM.products(casedata)[4] => 1)

    @test sum(
        case[:nodes][5].cap[t] == StrategicProfile([OperationalProfile([20,20,20,20,25,30,35,35,40,40,40,40,40,35,35,30,60,30,35,30,25,20,20,20]),
                                                    OperationalProfile([20,20,20,20,25,30,35,35,40,40,40,40,40,35,35,30,60,30,35,30,25,20,20,20]),
                                                    OperationalProfile([20,20,20,20,25,30,35,35,40,40,40,40,40,35,35,30,60,30,35,30,25,20,20,20]),
                                                    OperationalProfile([20,20,20,20,25,30,35,35,40,40,40,40,40,35,35,30,60,30,35,30,25,20,20,20])]
                                                    )[t] for t ∈ case[:T]) == length(case[:T])
    @test case[:nodes][5].penalty[:surplus].val == 20
    @test case[:nodes][5].penalty[:deficit].val == 1e6
    @test case[:nodes][5].input == Dict(CEM.products(casedata)[2] => 1)

    @test case[:nodes][6].rate_cap == FixedProfile(Int64(15))
    @test case[:nodes][6].stor_cap == FixedProfile(Int64(30))
    @test case[:nodes][6].opex_var == FixedProfile(0.1)
    @test case[:nodes][6].opex_fixed == FixedProfile(2)
    @test case[:nodes][6].stor_res == CEM.products(casedata)[2]
    @test case[:nodes][6].input == Dict(CEM.products(casedata)[2] => 1)
    @test case[:nodes][6].output == Dict(CEM.products(casedata)[2] => 0.95)

    # Check links
    @test sum(case[:links][n] isa Direct for n in 1:length(case[:links])) == length(case[:links])

    # Check global data
    @test "NG" ∈ [x.id for x ∈ keys(case[:global_data]["Emission_Limit"])]
    @test "CO2" ∈ [x.id for x ∈ keys(case[:global_data]["Emission_Limit"])]
    @test case[:global_data]["Emission_Limit"][CEM.products(casedata)[3]].val == Int(1e6)
    @test [
        x.val for x ∈ case[:global_data]["Emission_Limit"][CEM.products(casedata)[4]].vals
    ] == [450, 400, 350, 300]

    @test "NG" ∈ [x.id for x ∈ keys(case[:global_data]["Emission_Price"])]
    @test "CO2" ∈ [x.id for x ∈ keys(case[:global_data]["Emission_Price"])]
    @test case[:global_data]["Emission_Price"][CEM.products(casedata)[3]].val == Int(0)
    @test [
        x.val for x ∈ case[:global_data]["Emission_Price"][CEM.products(casedata)[4]].vals
    ] == [30, 60, 100, 150]

    # Check emission data
    for i ∈ [3,4,7,8,9]
        @test !isempty(filter(x -> isa(x, EmissionsData), case[:nodes][i].data))
    end
    @test filter(x -> isa(x, EmissionsData), case[:nodes][3].data)[1].co2_capture == 0.9
    @test isa((filter(x -> isa(x, EmissionsData), case[:nodes][3].data)[1]), CaptureEnergyEmissions)
    @test isa((filter(x -> isa(x, EmissionsData), case[:nodes][4].data)[1]), EmissionsEnergy)
    @test isa((filter(x -> isa(x, EmissionsData), case[:nodes][7].data)[1]), CaptureProcessEnergyEmissions)
    @test isa((filter(x -> isa(x, EmissionsData), case[:nodes][8].data)[1]), CaptureProcessEmissions)
    @test isa((filter(x -> isa(x, EmissionsData), case[:nodes][9].data)[1]), EmissionsProcess)
end;
