storyline = CEM.RefStoryline("Default")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
casetype = CEM.GeoBaseCase()
type_of_model = InvestmentModel
casename = "case_geo"

m, case = CEM.create_model(datafolder, type_of_model, casename, T, storyline, casetype)

set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

Bergen = filter(x -> x.name == "Bergen", case[:areas])[1]
Trondheim = filter(x -> x.name == "Trondheim", case[:areas])[1]
Oslo = filter(x -> x.name == "Oslo", case[:areas])[1]

Osl_Tro = filter(x -> (x.from == Oslo) && (x.to == Trondheim), case[:transmission])[1]
Osl_Ber = filter(x -> (x.from == Oslo) && (x.to == Bergen), case[:transmission])[1]
Ber_Tro = filter(x -> (x.from == Bergen) && (x.to == Trondheim), case[:transmission])[1]

@testset "Inv Geography Data" begin
    mode1 = filter(x -> (x.id == "OverheadLine_50MW_Oslo_Bergen"), Osl_Ber.modes)[1]
    inv_data = filter(x -> isa(x, TransInvData), mode1.data)[1]
    @test inv_data.capex_trans == FixedProfile(500) * 10 # distance set to 10
    @test inv_data.trans_max_inst == FixedProfile(1000)
    @test inv_data.trans_max_add == FixedProfile(1000)
    @test inv_data.trans_min_add == FixedProfile(0)
    @test inv_data.inv_mode == ContinuousInvestment()
    @test inv_data.trans_start == nothing
    @test inv_data.trans_increment == FixedProfile(0)
    @test inv_data.capex_trans_offset == FixedProfile(0)

    mode2 = filter(x -> (x.id == "LNG_Ship_100MW_Oslo_Bergen"), Osl_Ber.modes)[1]
    inv_data = filter(x -> isa(x, TransInvData), mode2.data)[1]
    @test inv_data.capex_trans == FixedProfile(200)
    @test inv_data.trans_max_inst == FixedProfile(500)
    @test inv_data.trans_max_add == FixedProfile(100)
    @test inv_data.trans_min_add == FixedProfile(20)
    @test inv_data.inv_mode == DiscreteInvestment()
    @test inv_data.trans_start == 0
    @test inv_data.trans_increment == FixedProfile(20)
    @test inv_data.capex_trans_offset == FixedProfile(0)

    mode1 = filter(x -> (x.id == "NG_Pipeline_35MW_Oslo_Trondheim"), Osl_Tro.modes)[1]
    inv_data = filter(x -> isa(x, TransInvData), mode1.data)[1]
    @test inv_data.capex_trans == FixedProfile(250)
    @test inv_data.trans_max_inst == FixedProfile(550)
    @test inv_data.trans_max_add == FixedProfile(150)
    @test inv_data.trans_min_add == FixedProfile(25)
    @test inv_data.inv_mode == SemiContinuousInvestment()
    @test inv_data.trans_start == 25
    @test inv_data.trans_increment == FixedProfile(0)
    @test inv_data.capex_trans_offset == FixedProfile(0)

    mode2 = filter(x -> (x.id == "NG_Pipeline_Linepack_Oslo_Trondheim"), Osl_Tro.modes)[1]
    inv_data = filter(x -> isa(x, TransInvData), mode2.data)[1]
    @test inv_data.capex_trans == FixedProfile(250)
    @test inv_data.trans_max_inst == FixedProfile(550)
    @test inv_data.trans_max_add == FixedProfile(150)
    @test inv_data.trans_min_add == FixedProfile(25)
    @test inv_data.inv_mode == SemiContinuousOffsetInvestment()
    @test inv_data.trans_start == 25
    @test inv_data.trans_increment == FixedProfile(0)
    @test inv_data.capex_trans_offset == FixedProfile(50)

    mode1 = filter(x -> (x.id == "Powerline_50_Bergen_Trondheim"), Ber_Tro.modes)[1]
    inv_data = filter(x -> isa(x, TransInvData), mode1.data)[1]
    @test inv_data.capex_trans == FixedProfile(500) * 430.1502 #distance Bergen - Trondheim
    @test inv_data.trans_max_inst == FixedProfile(1000)
    @test inv_data.trans_max_add == FixedProfile(1000)
    @test inv_data.trans_min_add == FixedProfile(0)
    @test inv_data.inv_mode == ContinuousInvestment()
    @test inv_data.trans_start == nothing
    @test inv_data.trans_increment == FixedProfile(0)
    @test inv_data.capex_trans_offset == FixedProfile(0)

    mode2 = filter(x -> (x.id == "LNG_Ship_100MW_Bergen_Trondheim"), Ber_Tro.modes)[1]
    inv_data = filter(x -> isa(x, TransInvData), mode2.data)[1]
    @test inv_data.capex_trans == FixedProfile(200)
    @test inv_data.trans_max_inst == FixedProfile(500)
    @test inv_data.trans_max_add == FixedProfile(100)
    @test inv_data.trans_min_add == FixedProfile(20)
    @test inv_data.inv_mode == DiscreteInvestment()
    @test inv_data.trans_start == 0
    @test inv_data.trans_increment == FixedProfile(20)
    @test inv_data.capex_trans_offset == FixedProfile(0)
end;
