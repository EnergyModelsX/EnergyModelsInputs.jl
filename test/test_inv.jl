storyline = CEM.RefStoryline("Storyline_Test")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
case = CEM.BaseCase()
casedata, merge_folder = CEM.create_casedata(datafolder, storyline, "CaseDesc", case, T)

modeltype = InvestmentModel(
    CEM.global_data(casedata)["Emission_Limit"],
    CEM.global_data(casedata)["Emission_Price"],
    CEM.products(casedata)[4],
    CEM.global_data(casedata)["Discount_Rate"],
)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Investment Data" begin
    for i ∈ [2,3,4,7,8,9]
        @test !isempty(filter(x -> isa(x, InvData), case[:nodes][i].data))
    end
    @test !isempty(filter(x -> isa(x, InvDataStorage), case[:nodes][6].data))

    #InvData Source1
    inv_data = filter(x -> isa(x, InvData), case[:nodes][2].data)[1]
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
    inv_data = filter(x -> isa(x, InvData), case[:nodes][3].data)[1]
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
    inv_data = filter(x -> isa(x, InvData), case[:nodes][4].data)[1]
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
    inv_data = filter(x -> isa(x, InvDataStorage), case[:nodes][6].data)[1]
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
    inv_data = filter(x -> isa(x, InvData), case[:nodes][7].data)[1]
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
    inv_data = filter(x -> isa(x, InvData), case[:nodes][8].data)[1]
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
    inv_data = filter(x -> isa(x, InvData), case[:nodes][9].data)[1]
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
