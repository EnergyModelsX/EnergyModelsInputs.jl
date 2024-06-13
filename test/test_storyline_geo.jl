storyline = CEM.RefStoryline("Storyline_Test")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
casetype = CEM.GeoBaseCase()
type_of_model = OperationalModel
casename = "case_geo"

m, case = CEM.create_model(datafolder, type_of_model, casename, T, storyline, casetype)

set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Geography Data" begin
    Coal = filter(x -> x.id == "Coal", case[:products])[1]
    Power = filter(x -> x.id == "Power", case[:products])[1]
    NG = filter(x -> x.id == "NG", case[:products])[1]
    CO2 = filter(x -> x.id == "CO2", case[:products])[1]

    Test4_Ber = filter(x -> x.id == "Berg_Test4", case[:nodes])[1]
    Test4_Tro = filter(x -> x.id == "Trondheim_Test4", case[:nodes])[1]
    @test Test4_Ber.opex_fixed == FixedProfile(20)
    @test Test4_Tro.opex_fixed == FixedProfile(20)

    @test length(case[:areas]) == 3
    @test length(case[:nodes]) == 17
    @test length(case[:transmission]) == 3
    @test sum(length(case[:transmission][i].modes) for i ∈ 1:3) == 6

    Bergen = filter(x -> x.name == "Bergen", case[:areas])[1]
    Trondheim = filter(x -> x.name == "Trondheim", case[:areas])[1]
    Oslo = filter(x -> x.name == "Oslo", case[:areas])[1]

    @test typeof(Bergen) == EMG.RefArea
    @test typeof(Trondheim) == EMG.RefArea
    @test typeof(Oslo) == EMG.LimitedExchangeArea

    @test Bergen.lat == 5.334
    @test Trondheim.lat == 10.398
    @test Oslo.lat == 10.751

    @test Bergen.lon == 60.389
    @test Trondheim.lon == 63.437
    @test Oslo.lon == 59.921

    @test [x.val for x ∈ Oslo.limit[Power].vals] == [300, 300, 300, 300]
    @test [x.val for x ∈ Oslo.limit[NG].vals] == [200, 200, 200, 200]

    Osl_Tro = filter(x -> (x.from == Oslo) && (x.to == Trondheim), case[:transmission])[1]
    Osl_Ber = filter(x -> (x.from == Oslo) && (x.to == Bergen), case[:transmission])[1]
    Ber_Tro = filter(x -> (x.from == Bergen) && (x.to == Trondheim), case[:transmission])[1]

    @test typeof(Osl_Ber) == EMG.Transmission
    @test typeof(Osl_Tro) == EMG.Transmission
    @test typeof(Ber_Tro) == EMG.Transmission

    mode1 = filter(x -> (x.id == "OverheadLine_50MW_Oslo_Bergen"), Osl_Ber.modes)[1]
    mode2 = filter(x -> (x.id == "LNG_Ship_100MW_Oslo_Bergen"), Osl_Ber.modes)[1]
    @test typeof(mode1) == EMG.RefStatic
    @test mode1.resource == Power
    @test mode1.trans_cap == FixedProfile(Int64(50))
    @test mode1.trans_loss == FixedProfile(Float64(0.05)) * 20 #distance set to 10
    @test mode1.opex_var == FixedProfile(Int64(0))
    @test mode1.opex_fixed == FixedProfile(Int64(0))
    @test mode1.directions == 2
    @test typeof(mode2) == EMG.RefDynamic
    @test mode2.resource == NG
    @test mode2.trans_cap == FixedProfile(Int64(100))
    @test mode2.trans_loss == FixedProfile(Float64(0.05))
    @test mode2.opex_var == FixedProfile(Int64(0))
    @test mode2.opex_fixed == FixedProfile(Int64(0))
    @test mode2.directions == 1

    mode1 = filter(x -> (x.id == "NG_Pipeline_35MW_Oslo_Trondheim"), Osl_Tro.modes)[1]
    mode2 = filter(x -> (x.id == "NG_Pipeline_Linepack_Oslo_Trondheim"), Osl_Tro.modes)[1]
    @test typeof(mode1) == EMG.PipeSimple
    @test mode1.inlet == NG
    @test mode1.outlet == NG
    @test mode1.consuming == NG
    @test mode1.consumption_rate == FixedProfile(Float64(0.01))
    @test mode1.trans_cap == FixedProfile(Int64(35))
    @test mode1.trans_loss == FixedProfile(Float64(0.01))
    @test mode1.opex_var == FixedProfile(Int64(0))
    @test mode1.opex_fixed == FixedProfile(Int64(0))
    @test mode1.directions == 1
    @test typeof(mode2) == EMG.PipeLinepackSimple
    @test mode2.inlet == NG
    @test mode2.outlet == NG
    @test mode2.consuming == NG
    @test mode2.consumption_rate == FixedProfile(Float64(0.01))
    @test mode2.trans_cap == FixedProfile(Int64(0))
    @test mode2.trans_loss == FixedProfile(Float64(0.01))
    @test mode2.opex_var == FixedProfile(Int64(0))
    @test mode2.opex_fixed == FixedProfile(Int64(0))
    @test mode2.energy_share == 0.1
    @test mode2.directions == 1

    mode1 = filter(x -> (x.id == "Powerline_50_Bergen_Trondheim"), Ber_Tro.modes)[1]
    mode2 = filter(x -> (x.id == "LNG_Ship_100MW_Bergen_Trondheim"), Ber_Tro.modes)[1]
    @test typeof(mode1) == EMG.RefStatic
    @test mode1.id == "Powerline_50_Bergen_Trondheim"
    @test mode1.resource == Power
    @test mode1.trans_cap == FixedProfile(Int64(50))
    @test mode1.trans_loss == FixedProfile(Float64(0.05)) * 430.1502 #distance Bergen - Trondheim
    @test mode1.opex_var == FixedProfile(Int64(0))
    @test mode1.opex_fixed == FixedProfile(Int64(0))
    @test mode1.directions == 2
    @test typeof(mode2) == EMG.RefDynamic
    @test mode2.id == "LNG_Ship_100MW_Bergen_Trondheim"
    @test mode2.resource == NG
    @test mode2.trans_cap == FixedProfile(Int64(100))
    @test mode2.trans_loss == FixedProfile(Float64(0.05))
    @test mode2.opex_var == FixedProfile(Int64(0))
    @test mode2.opex_fixed == FixedProfile(Int64(0))
    @test mode2.directions == 1

    @test length(case[:links]) == 19
    @test length(findall(x -> occursin("Berg", x.id), case[:links])) == 6
    @test length(findall(x -> occursin("Trondheim", x.id), case[:links])) == 6
    @test length(findall(x -> occursin("Oslo", x.id), case[:links])) == 7
end;
