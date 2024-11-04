storyline = RefStoryline("Default")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
casetype = GeoBaseCase()
type_of_model = InvestmentModel
casename = "case_geo"

m, case = setup_case_model(datafolder, type_of_model, casename, T, storyline, casetype)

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
    inv_data = filter(x -> isa(x, InvestmentData), mode1.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == NoStartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(500) * 10 # distance set to 10
    @test EMI.max_installed(inv_data.cap) == FixedProfile(1000)
    @test EMI.max_add(inv_data.cap) == FixedProfile(1000)
    @test EMI.min_add(inv_data.cap) == FixedProfile(0)
    @test inv_data.cap.inv_mode == ContinuousInvestment(FixedProfile(0), FixedProfile(1000))

    mode2 = filter(x -> (x.id == "LNG_Ship_100MW_Oslo_Bergen"), Osl_Ber.modes)[1]
    inv_data = filter(x -> isa(x, InvestmentData), mode2.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == NoStartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(200)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(500)
    @test inv_data.cap.inv_mode == DiscreteInvestment(FixedProfile(20))

    mode1 = filter(x -> (x.id == "NG_Pipeline_35MW_Oslo_Trondheim"), Osl_Tro.modes)[1]
    inv_data = filter(x -> isa(x, InvestmentData), mode1.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == StartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(250)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(550)
    @test EMI.max_add(inv_data.cap) == FixedProfile(150)
    @test EMI.min_add(inv_data.cap) == FixedProfile(25)
    @test inv_data.cap.inv_mode ==
          SemiContinuousInvestment(FixedProfile(25), FixedProfile(150))
    @test inv_data.cap.initial == FixedProfile(25)

    mode2 = filter(x -> (x.id == "NG_Pipeline_Linepack_Oslo_Trondheim"), Osl_Tro.modes)[1]
    inv_data = filter(x -> isa(x, InvestmentData), mode2.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == StartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(250)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(550)
    @test EMI.max_add(inv_data.cap) == FixedProfile(150)
    @test EMI.min_add(inv_data.cap) == FixedProfile(25)
    @test EMI.capex_offset(inv_data.cap) == FixedProfile(50)
    @test inv_data.cap.inv_mode == SemiContinuousOffsetInvestment(
        FixedProfile(25),
        FixedProfile(150),
        FixedProfile(50),
    )
    @test inv_data.cap.initial == FixedProfile(25)

    mode1 = filter(x -> (x.id == "Powerline_50_Bergen_Trondheim"), Ber_Tro.modes)[1]
    inv_data = filter(x -> isa(x, InvestmentData), mode1.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == NoStartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(500) * 430.1502 #distance Bergen - Trondheim
    @test EMI.max_installed(inv_data.cap) == FixedProfile(1000)
    @test EMI.max_add(inv_data.cap) == FixedProfile(1000)
    @test EMI.min_add(inv_data.cap) == FixedProfile(0)
    @test inv_data.cap.inv_mode == ContinuousInvestment(FixedProfile(0), FixedProfile(1000))

    mode2 = filter(x -> (x.id == "LNG_Ship_100MW_Bergen_Trondheim"), Ber_Tro.modes)[1]
    inv_data = filter(x -> isa(x, InvestmentData), mode2.data)[1]
    @test typeof(inv_data) <: EMB.SingleInvData
    @test typeof(inv_data.cap) == NoStartInvData
    @test EMI.capex(inv_data.cap) == FixedProfile(200)
    @test EMI.max_installed(inv_data.cap) == FixedProfile(500)
    @test inv_data.cap.inv_mode == DiscreteInvestment(FixedProfile(20))
end;
