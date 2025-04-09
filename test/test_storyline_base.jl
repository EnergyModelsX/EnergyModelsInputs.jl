storyline = RefStoryline("Storyline_Test")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
casetype = BaseCase()
type_of_model = OperationalModel
casename = "case_base"

m, case = setup_case_model(datafolder, type_of_model, casename, T, storyline, casetype)

set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Reading Data" begin
    # test of the resources
    Coal = filter(x -> x.id == "coal", case[:products])[1]
    Power = filter(x -> x.id == "power", case[:products])[1]
    NG = filter(x -> x.id == "ng", case[:products])[1]
    CO2 = filter(x -> x.id == "CO2", case[:products])[1]

    @test Coal isa ResourceCarrier
    @test Power isa ResourceCarrier
    @test NG isa ResourceEmit
    @test CO2 isa ResourceEmit

    Av = filter(x -> x.id == "Availability", case[:nodes])[1]
    Source1 = filter(x -> x.id == "source_ng", case[:nodes])[1]
    Test1 = filter(x -> x.id == "ng_ccgt_a", case[:nodes])[1]
    Test4 = filter(x -> x.id == "ng_ccgt_b", case[:nodes])[1]
    Sink1 = filter(x -> x.id == "demand_el", case[:nodes])[1]
    Stor1 = filter(x -> x.id == "battery_a", case[:nodes])[1]
    Test2 = filter(x -> x.id == "ng_ccgt_c", case[:nodes])[1]
    Test3 = filter(x -> x.id == "ng_ccgt_d", case[:nodes])[1]
    Test5 = filter(x -> x.id == "ng_ccgt_e", case[:nodes])[1]
    Source2 = filter(x -> x.id == "source_coal", case[:nodes])[1]
    Sink2 = filter(x -> x.id == "demand_coal", case[:nodes])[1]

    # General tests of proper type attribution
    @test Source1 isa RefSource
    @test Test1 isa RefNetworkNode
    @test Test4 isa RefNetworkNode
    @test Sink1 isa RefSink
    @test Stor1 isa RefStorage
    @test Test2 isa RefNetworkNode
    @test Test3 isa RefNetworkNode
    @test Test5 isa RefNetworkNode

    # Check data transformation and values in nodes
    @test Source1.cap == FixedProfile(Float64(1e6))
    @test Source1.opex_var == FixedProfile(Int64(30))
    @test Source1.opex_fixed == FixedProfile(Int64(0))
    @test Source1.output == Dict(NG => 1)

    @test Test1.cap == FixedProfile(Int64(25))
    @test Test1.opex_var == FixedProfile(5.5)
    @test Test1.opex_fixed == FixedProfile(0.5)
    @test Test1.input == Dict(NG => 2)
    @test Test1.output == Dict(Power => 1, CO2 => 1)

    @test sum(Test4.cap[t] == StrategicProfile([10, 15, 20, 30])[t] for t ∈ case[:T]) ==
          length(case[:T])
    @test Test4.opex_var == FixedProfile(5.5)
    @test Test4.opex_fixed == FixedProfile(10)
    @test Test4.input == Dict(NG => 1.5)
    @test Test4.output == Dict(Power => 1, CO2 => 1)

    @test sum(
        Sink1.cap[t] == StrategicProfile([
            OperationalProfile([
                20, 20, 20, 20, 25, 30, 35, 35, 40, 40, 40, 40, 40, 35, 35, 30, 60, 30, 35,
                30, 25, 20, 20, 20,
            ]),
            OperationalProfile([
                20, 20, 20, 20, 25, 30, 35, 35, 40, 40, 40, 40, 40, 35, 35, 30, 60, 30, 35,
                30, 25, 20, 20, 20,
            ]),
            OperationalProfile([
                20, 20, 20, 20, 25, 30, 35, 35, 40, 40, 40, 40, 40, 35, 35, 30, 60, 30, 35,
                30, 25, 20, 20, 20,
            ]),
            OperationalProfile([
                20, 20, 20, 20, 25, 30, 35, 35, 40, 40, 40, 40, 40, 35, 35, 30, 60, 30, 35,
                30, 25, 20, 20, 20,
            ])])[t] for t ∈ case[:T]
    ) == length(case[:T])
    @test Sink1.penalty[:surplus].val == 20
    @test Sink1.penalty[:deficit].val == 1e6
    @test Sink1.input == Dict(Power => 1)

    @test capacity(charge(Stor1)) == FixedProfile(Int64(15))
    @test capacity(level(Stor1)) == FixedProfile(Int64(30))
    @test opex_var(charge(Stor1)) == FixedProfile(0.1)
    @test opex_fixed(level(Stor1)) == FixedProfile(2)
    @test Stor1.stor_res == Power
    @test Stor1.input == Dict(Power => 1)
    @test Stor1.output == Dict(Power => 0.95)

    # Check links
    @test length(case[:links]) == 19
    @test sum(case[:links][n] isa Direct for n ∈ 1:length(case[:links])) ==
          length(case[:links])

    @test length(findall(x -> x.to == Av || x.from == Av, case[:links])) == 18
    @test length(findall(x -> x.to == Source1 || x.from == Source1, case[:links])) == 1
    @test length(findall(x -> x.to == Test1 || x.from == Test1, case[:links])) == 2
    @test length(findall(x -> x.to == Test4 || x.from == Test4, case[:links])) == 2
    @test length(findall(x -> x.to == Sink1 || x.from == Sink1, case[:links])) == 1
    @test length(findall(x -> x.to == Stor1 || x.from == Stor1, case[:links])) == 2
    @test length(findall(x -> x.to == Test2 || x.from == Test2, case[:links])) == 2
    @test length(findall(x -> x.to == Test3 || x.from == Test3, case[:links])) == 2
    @test length(findall(x -> x.to == Test5 || x.from == Test5, case[:links])) == 2
    @test length(findall(x -> x.to == Source2 || x.from == Source2, case[:links])) == 1
    @test length(findall(x -> x.to == Sink2 || x.from == Sink2, case[:links])) == 1

    # Check global data
    @test "ng" ∈ [x.id for x ∈ keys(case[:global_data]["emission_limit"])]
    @test "CO2" ∈ [x.id for x ∈ keys(case[:global_data]["emission_limit"])]
    @test case[:global_data]["emission_limit"][NG].val == Int(1e6)
    @test [x.val for x ∈ case[:global_data]["emission_limit"][CO2].vals] ==
          [450, 400, 350, 300]

    @test "ng" ∈ [x.id for x ∈ keys(case[:global_data]["emission_price"])]
    @test "CO2" ∈ [x.id for x ∈ keys(case[:global_data]["emission_price"])]
    @test case[:global_data]["emission_price"][NG].val == Int(0)
    @test [x.val for x ∈ case[:global_data]["emission_price"][CO2].vals] ==
          [30, 60, 100, 150]

    # Check emission data
    CO2 = CO2
    @test filter(x -> isa(x, EmissionsData), Test1.data)[1].co2_capture == 0.9
    @test filter(x -> isa(x, EmissionsData), Test3.data)[1].emissions[CO2].val == 0.6
    @test isa((filter(x -> isa(x, EmissionsData), Test1.data)[1]), CaptureEnergyEmissions)
    @test isa((filter(x -> isa(x, EmissionsData), Test4.data)[1]), EmissionsEnergy)
    @test isa(
        (filter(x -> isa(x, EmissionsData), Test2.data)[1]),
        CaptureProcessEnergyEmissions,
    )
    @test isa((filter(x -> isa(x, EmissionsData), Test3.data)[1]), CaptureProcessEmissions)
    @test isa((filter(x -> isa(x, EmissionsData), Test5.data)[1]), EmissionsProcess)
end;
