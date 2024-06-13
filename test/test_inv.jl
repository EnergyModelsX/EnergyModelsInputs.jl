storyline = CEM.RefStoryline("Default")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
casetype = CEM.BaseCase()
type_of_model = InvestmentModel
casename = "case_base"

m, case = CEM.create_model(datafolder, type_of_model, casename, T, storyline, casetype)

set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Investment Data" begin
    Source1 = filter(x -> x.id == "Source1", case[:nodes])[1]
    Test1 = filter(x -> x.id == "Test1", case[:nodes])[1]
    Test4 = filter(x -> x.id == "Test4", case[:nodes])[1]
    Sink1 = filter(x -> x.id == "Sink1", case[:nodes])[1]
    Stor1 = filter(x -> x.id == "Stor1", case[:nodes])[1]
    Test2 = filter(x -> x.id == "Test2", case[:nodes])[1]
    Test3 = filter(x -> x.id == "Test3", case[:nodes])[1]
    Test5 = filter(x -> x.id == "Test5", case[:nodes])[1]

    #InvData Source1
    inv_data = filter(x -> isa(x, InvData), Source1.data)[1]
    @test inv_data.capex_cap == FixedProfile(600)
    @test inv_data.cap_max_inst == FixedProfile(1e12)
    @test inv_data.cap_max_add == FixedProfile(200)
    @test inv_data.cap_min_add == FixedProfile(10)
    @test inv_data.inv_mode == DiscreteInvestment()
    @test inv_data.cap_start == 20
    @test inv_data.cap_increment == FixedProfile(5)
    @test inv_data.life_mode == RollingLife()
    @test inv_data.lifetime == FixedProfile(15)

    #InvData Test1
    inv_data = filter(x -> isa(x, InvData), Test1.data)[1]
    @test inv_data.capex_cap == FixedProfile(400)
    @test inv_data.cap_max_inst == FixedProfile(50)
    @test inv_data.cap_max_add == FixedProfile(10)
    @test inv_data.cap_min_add == FixedProfile(0)
    @test inv_data.inv_mode == ContinuousInvestment()
    @test inv_data.cap_start == 20
    @test inv_data.cap_increment == FixedProfile(0)
    @test inv_data.life_mode == UnlimitedLife()
    @test inv_data.lifetime == FixedProfile(0)

    #InvData Test4
    inv_data = filter(x -> isa(x, InvData), Test4.data)[1]
    @test inv_data.capex_cap == FixedProfile(600)
    @test inv_data.cap_max_inst == FixedProfile(200)
    @test inv_data.cap_max_add == FixedProfile(200)
    @test inv_data.cap_min_add == FixedProfile(10)
    @test inv_data.inv_mode == SemiContinuousInvestment()
    @test inv_data.cap_start == nothing
    @test inv_data.cap_increment == FixedProfile(0)
    @test inv_data.life_mode == UnlimitedLife()
    @test inv_data.lifetime == FixedProfile(0)

    #InvData Stor1
    inv_data = filter(x -> isa(x, InvDataStorage), Stor1.data)[1]
    @test inv_data.capex_rate == FixedProfile(600)
    @test inv_data.rate_max_inst == FixedProfile(200)
    @test inv_data.rate_max_add == FixedProfile(200)
    @test inv_data.rate_min_add == FixedProfile(10)
    @test inv_data.capex_stor == FixedProfile(50)
    @test inv_data.stor_max_inst == FixedProfile(200)
    @test inv_data.stor_max_add == FixedProfile(200)
    @test inv_data.stor_min_add == FixedProfile(0)
    @test inv_data.inv_mode == ContinuousInvestment()
    @test inv_data.rate_start == nothing
    @test inv_data.stor_start == nothing
    @test inv_data.rate_increment == FixedProfile(0)
    @test inv_data.stor_increment == FixedProfile(0)
    @test inv_data.life_mode == UnlimitedLife()
    @test inv_data.lifetime == FixedProfile(0)

    #InvData Test2
    inv_data = filter(x -> isa(x, InvData), Test2.data)[1]
    @test inv_data.capex_cap == FixedProfile(300)
    @test inv_data.cap_max_inst == FixedProfile(150)
    @test inv_data.cap_max_add == FixedProfile(25)
    @test inv_data.cap_min_add == FixedProfile(0)
    @test inv_data.inv_mode == BinaryInvestment()
    @test inv_data.cap_start == 25
    @test inv_data.cap_increment == FixedProfile(0)
    @test inv_data.life_mode == PeriodLife()
    @test inv_data.lifetime == FixedProfile(15)

    #InvData Test3
    inv_data = filter(x -> isa(x, InvData), Test3.data)[1]
    @test inv_data.capex_cap == FixedProfile(450)
    @test inv_data.cap_max_inst == FixedProfile(35)
    @test inv_data.cap_max_add == FixedProfile(200)
    @test inv_data.cap_min_add == FixedProfile(0)
    @test inv_data.inv_mode == FixedInvestment()
    @test inv_data.cap_start == nothing
    @test inv_data.cap_increment == FixedProfile(0)
    @test inv_data.life_mode == StudyLife()
    @test inv_data.lifetime == FixedProfile(15)

    #InvData Test5
    inv_data = filter(x -> isa(x, InvData), Test5.data)[1]
    @test inv_data.capex_cap == FixedProfile(450)
    @test inv_data.cap_max_inst == FixedProfile(35)
    @test inv_data.cap_max_add == FixedProfile(200)
    @test inv_data.cap_min_add == FixedProfile(0)
    @test inv_data.inv_mode == SemiContinuousOffsetInvestment()
    @test inv_data.cap_start == nothing
    @test inv_data.cap_increment == FixedProfile(0)
    @test inv_data.life_mode == UnlimitedLife()
    @test inv_data.lifetime == FixedProfile(0)
end;
