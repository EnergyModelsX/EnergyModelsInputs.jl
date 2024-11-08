T = TwoLevel(4, 1, SimpleTimes(24, 2))
casetype = BaseCase()
type_of_model = OperationalModel
casename = "case_EMRP"

m, case = setup_case_model(datafolder, type_of_model, casename, T, casetype)

set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Reading Data" begin
    # test of the resources
    Power = filter(x -> x.id == "Power", case[:products])[1]

    @test Power isa ResourceCarrier

    NonDisRES1 = filter(x -> x.id == "NonDisRES1", case[:nodes])[1]
    HydroStor1 = filter(x -> x.id == "HydroStor1", case[:nodes])[1]
    PumpedHydroStor1 = filter(x -> x.id == "PumpedHydroStor1", case[:nodes])[1]

    # General tests of proper type attribution
    @test NonDisRES1 isa NonDisRES
    @test HydroStor1 isa HydroStor
    @test PumpedHydroStor1 isa PumpedHydroStor

    # Check data transformation and values in nodes
    @test NonDisRES1.cap == FixedProfile(Int64(2))
    @test NonDisRES1.opex_var == FixedProfile(10)
    @test NonDisRES1.opex_fixed == FixedProfile(10)
    @test NonDisRES1.output == Dict(Power => 1)

    @test capacity(discharge(HydroStor1)) == FixedProfile(Int64(2))
    @test capacity(level(HydroStor1)) == FixedProfile(Int64(40))
    @test opex_var(discharge(HydroStor1)) == FixedProfile(10)
    @test opex_fixed(level(HydroStor1)) == FixedProfile(11)
    @test sum(
        HydroStor1.level_init[t] == StrategicProfile([FixedProfile(20), FixedProfile(25),
            FixedProfile(30), FixedProfile(20)])[t] for t ∈ case[:T]
    ) == length(case[:T])
    @test HydroStor1.level_inflow == FixedProfile(12)
    @test sum(
        HydroStor1.level_min[t] == StrategicProfile([FixedProfile(0.1), FixedProfile(0.2),
            FixedProfile(0.05), FixedProfile(0.1)])[t] for t ∈ case[:T]
    ) == length(case[:T])
    @test HydroStor1.stor_res == Power
    @test HydroStor1.input == Dict(Power => 0.9)
    @test HydroStor1.output == Dict(Power => 1)

    @test capacity(discharge(PumpedHydroStor1)) == FixedProfile(Int64(3))
    @test capacity(charge(PumpedHydroStor1)) == FixedProfile(Int64(3))
    @test capacity(level(PumpedHydroStor1)) == FixedProfile(Int64(45))
    @test opex_var(charge(PumpedHydroStor1)) == FixedProfile(6)
    @test opex_var(discharge(PumpedHydroStor1)) == FixedProfile(7)
    @test opex_fixed(level(PumpedHydroStor1)) == FixedProfile(10)
    @test sum(
        PumpedHydroStor1.level_init[t] ==
        StrategicProfile([FixedProfile(20 * 0.7), FixedProfile(25 * 0.7),
            FixedProfile(30 * 0.7), FixedProfile(20 * 0.7)])[t] for t ∈ case[:T]
    ) == length(case[:T])
    @test PumpedHydroStor1.level_inflow == FixedProfile(8)
    @test sum(
        PumpedHydroStor1.level_min[t] ==
        StrategicProfile([FixedProfile(0.07), FixedProfile(0.14),
            FixedProfile(0.035), FixedProfile(0.07)])[t] for t ∈ case[:T]
    ) == length(case[:T])
    @test PumpedHydroStor1.stor_res == Power
    @test PumpedHydroStor1.input == Dict(Power => 0.9)
    @test PumpedHydroStor1.output == Dict(Power => 1)

end;
