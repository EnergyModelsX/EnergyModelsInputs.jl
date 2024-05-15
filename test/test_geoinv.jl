storyline = CEM.RefStoryline("Storyline_Test")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
case = CEM.BaseCase()
casedata, merge_folder =
    CEM.create_casedatageo(datafolder, storyline, "GeoCaseDesc", case, T)

modeltype = InvestmentModel(
    CEM.global_data(casedata)["Emission_Limit"],
    CEM.global_data(casedata)["Emission_Price"],
    CEM.products(casedata)[4],
    CEM.global_data(casedata)["Discount_Rate"],
)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Inv Geography Data" begin

    inv_data = filter(x -> isa(x, TransInvData), case[:transmission][1].modes[1].data)[1]
    @test inv_data.capex_trans == FixedProfile(500)
    @test inv_data.trans_max_inst == FixedProfile(1000)
    @test inv_data.trans_max_add == FixedProfile(1000)
    @test inv_data.trans_min_add == FixedProfile(0)
    @test inv_data.inv_mode == ContinuousInvestment()
    @test inv_data.trans_start == nothing
    @test inv_data.trans_increment == FixedProfile(0)
    @test inv_data.capex_trans_offset == FixedProfile(0)


    inv_data = filter(x -> isa(x, TransInvData), case[:transmission][1].modes[2].data)[1]
    @test inv_data.capex_trans == FixedProfile(200)
    @test inv_data.trans_max_inst == FixedProfile(500)
    @test inv_data.trans_max_add == FixedProfile(100)
    @test inv_data.trans_min_add == FixedProfile(20)
    @test inv_data.inv_mode == DiscreteInvestment()
    @test inv_data.trans_start == 0
    @test inv_data.trans_increment == FixedProfile(20)
    @test inv_data.capex_trans_offset == FixedProfile(0)

    inv_data = filter(x -> isa(x, TransInvData), case[:transmission][2].modes[1].data)[1]
    @test inv_data.capex_trans == FixedProfile(250)
    @test inv_data.trans_max_inst == FixedProfile(550)
    @test inv_data.trans_max_add == FixedProfile(150)
    @test inv_data.trans_min_add == FixedProfile(25)
    @test inv_data.inv_mode == SemiContinuousInvestment()
    @test inv_data.trans_start == 25
    @test inv_data.trans_increment == FixedProfile(0)
    @test inv_data.capex_trans_offset == FixedProfile(0)

    inv_data = filter(x -> isa(x, TransInvData), case[:transmission][2].modes[2].data)[1]
    @test inv_data.capex_trans == FixedProfile(250)
    @test inv_data.trans_max_inst == FixedProfile(550)
    @test inv_data.trans_max_add == FixedProfile(150)
    @test inv_data.trans_min_add == FixedProfile(25)
    @test inv_data.inv_mode == SemiContinuousOffsetInvestment()
    @test inv_data.trans_start == 25
    @test inv_data.trans_increment == FixedProfile(0)
    @test inv_data.capex_trans_offset == FixedProfile(50)

    inv_data = filter(x -> isa(x, TransInvData), case[:transmission][3].modes[1].data)[1]
    @test inv_data.capex_trans == FixedProfile(500)
    @test inv_data.trans_max_inst == FixedProfile(1000)
    @test inv_data.trans_max_add == FixedProfile(1000)
    @test inv_data.trans_min_add == FixedProfile(0)
    @test inv_data.inv_mode == ContinuousInvestment()
    @test inv_data.trans_start == nothing
    @test inv_data.trans_increment == FixedProfile(0)
    @test inv_data.capex_trans_offset == FixedProfile(0)

    inv_data = filter(x -> isa(x, TransInvData), case[:transmission][3].modes[2].data)[1]
    @test inv_data.capex_trans == FixedProfile(200)
    @test inv_data.trans_max_inst == FixedProfile(500)
    @test inv_data.trans_max_add == FixedProfile(100)
    @test inv_data.trans_min_add == FixedProfile(20)
    @test inv_data.inv_mode == DiscreteInvestment()
    @test inv_data.trans_start == 0
    @test inv_data.trans_increment == FixedProfile(20)
    @test inv_data.capex_trans_offset == FixedProfile(0)
end;
