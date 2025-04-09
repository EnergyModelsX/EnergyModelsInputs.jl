storyline = RefStoryline("Default")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
casetype = BaseCase()
type_of_model = InvestmentModel
casename = "case_base"

m, case = setup_case_model(datafolder, type_of_model, casename, T, storyline, casetype)

set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Investment Data" begin
    Source1 = filter(x -> x.id == "source_ng", case[:nodes])[1]
    Test1 = filter(x -> x.id == "ng_ccgt_a", case[:nodes])[1]
    Test4 = filter(x -> x.id == "ng_ccgt_b", case[:nodes])[1]
    Sink1 = filter(x -> x.id == "demand_el", case[:nodes])[1]
    Stor1 = filter(x -> x.id == "battery_a", case[:nodes])[1]
    Test2 = filter(x -> x.id == "ng_ccgt_c", case[:nodes])[1]
    Test3 = filter(x -> x.id == "ng_ccgt_d", case[:nodes])[1]
    Test5 = filter(x -> x.id == "ng_ccgt_e", case[:nodes])[1]

    #InvData Source1
    inv_data = filter(x -> isa(x, InvestmentData), Source1.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == StartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(600)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(1e12)
    @test inv_data.cap.initial == FixedProfile(20)
    @test inv_data.cap.inv_mode == DiscreteInvestment(FixedProfile(5))
    @test inv_data.cap.life_mode == RollingLife(FixedProfile(15))

    #InvData Test1
    inv_data = filter(x -> isa(x, InvestmentData), Test1.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == StartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(400)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(50)
    @test inv_data.cap.inv_mode == ContinuousInvestment(FixedProfile(0), FixedProfile(10))
    @test inv_data.cap.initial == FixedProfile(20)
    @test inv_data.cap.life_mode == UnlimitedLife()

    #InvData Test4
    inv_data = filter(x -> isa(x, InvestmentData), Test4.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == NoStartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(600)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(200)
    @test EMI.max_add(inv_data.cap) == FixedProfile(200)
    @test EMI.min_add(inv_data.cap) == FixedProfile(10)
    @test inv_data.cap.inv_mode ==
          SemiContinuousInvestment(FixedProfile(10), FixedProfile(200))
    @test inv_data.cap.life_mode == UnlimitedLife()

    #InvData Stor1
    inv_data = filter(x -> isa(x, InvestmentData), Stor1.data)[1]
    @test_skip typeof(inv_data) <: EMB.StorageInvData
    @test typeof(inv_data.charge) == NoStartInvData
    @test typeof(inv_data.level) == NoStartInvData
    @test EMI.capex(inv_data.charge) == FixedProfile(600)
    @test EMI.max_installed(inv_data.charge) == FixedProfile(200)
    @test EMI.max_add(inv_data.charge) == FixedProfile(200)
    @test EMI.min_add(inv_data.charge) == FixedProfile(10)
    @test EMI.capex(inv_data.level) == FixedProfile(50)
    @test EMI.max_installed(inv_data.level) == FixedProfile(200)
    @test EMI.max_add(inv_data.level) == FixedProfile(200)
    @test EMI.min_add(inv_data.level) == FixedProfile(0)
    @test inv_data.charge.inv_mode ==
          ContinuousInvestment(FixedProfile(10), FixedProfile(200))
    @test inv_data.level.inv_mode ==
          ContinuousInvestment(FixedProfile(0), FixedProfile(200))
    @test inv_data.charge.life_mode == UnlimitedLife()
    @test inv_data.level.life_mode == UnlimitedLife()

    #InvData Test2
    inv_data = filter(x -> isa(x, InvestmentData), Test2.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == NoStartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(300)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(150)
    @test inv_data.cap.inv_mode == BinaryInvestment(FixedProfile(25))
    @test inv_data.cap.life_mode == PeriodLife(FixedProfile(15))

    #InvData Test3
    inv_data = filter(x -> isa(x, InvestmentData), Test3.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == NoStartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(450)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(35)
    @test inv_data.cap.inv_mode isa FixedInvestment
    @test inv_data.cap.inv_mode.cap isa StrategicProfile
    @test inv_data.cap.inv_mode.cap[first(strategic_periods(T))] == 25
    @test inv_data.cap.inv_mode.cap[last(strategic_periods(T))] == 35
    @test inv_data.cap.life_mode == StudyLife(FixedProfile(15))

    #InvData Test5
    inv_data = filter(x -> isa(x, InvestmentData), Test5.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == NoStartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(450)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(35)
    @test EMI.max_add(inv_data.cap) == FixedProfile(200)
    @test EMI.min_add(inv_data.cap) == FixedProfile(0)
    @test inv_data.cap.inv_mode == SemiContinuousOffsetInvestment(
        FixedProfile(0),
        FixedProfile(200),
        FixedProfile(65),
    )
    @test inv_data.cap.life_mode == UnlimitedLife()
    @test EMI.capex_offset(inv_data.cap) == FixedProfile(65)
end;
