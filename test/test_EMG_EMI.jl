# Create a sample test case for the system
𝒯 = TwoLevel(4, 1, SimpleTimes(24, 1))
𝒯ᴵⁿᵛ = strategic_periods(𝒯)
m, case, modeltype =
    setup_case_model(datafolder, InvestmentModel, 𝒯, GeoBaseCase("case_geo"))

# Run and solve the model
set_optimizer(m, optimizer_scip)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

# Extract the required values fom the model
𝒫 = get_products(case)
𝒩 = get_nodes(case)
ℒ = get_links(case)
𝒜 = get_areas(case)
ℒᵗʳᵃⁿˢ = get_transmissions(case)
ℳ = modes(ℒᵗʳᵃⁿˢ)
coal = filter(p -> p.id == "coal", 𝒫)[1]
power = filter(p -> p.id == "power", 𝒫)[1]
ng = filter(p -> p.id == "ng", 𝒫)[1]
co2 = filter(p -> p.id == "CO2", 𝒫)[1]

Bergen = filter(a -> a.name == "Bergen", 𝒜)[1]
Trondheim = filter(a -> a.name == "Trondheim", 𝒜)[1]
Oslo = filter(a -> a.name == "Oslo", 𝒜)[1]

osl_trd = filter(l -> (l.from == Oslo) && (l.to == Trondheim), ℒᵗʳᵃⁿˢ)[1]
osl_bgo = filter(l -> (l.from == Oslo) && (l.to == Bergen), ℒᵗʳᵃⁿˢ)[1]
bgo_trd = filter(l -> (l.from == Bergen) && (l.to == Trondheim), ℒᵗʳᵃⁿˢ)[1]

dist_bgo_trd = EMInp.Distances.haversine(
    (Bergen.lon, Bergen.lat), (Trondheim.lon, Trondheim.lat), 6372.8,
)

@testset "SingleInvData" begin
    # NoStartInvData, ContinuousInvestment, UnlimitedLife
    mode = filter(tm -> (tm.id == "Oslo_Bergen-powerline_osl_bgo"), ℳ)[1]
    inv_data = investment_data(mode)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, NoStartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(500)*10
    @test EMI.max_installed(emi_inv_data) == FixedProfile(1000)
    @test all(EMI.start_cap(mode, t_inv, emi_inv_data, :cap) == 50 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) ==
          ContinuousInvestment(FixedProfile(0), FixedProfile(1000))
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()

    # NoStartInvData, ContinuousInvestment, UnlimitedLife
    mode = filter(tm -> (tm.id == "Bergen_Trondheim-power_line_50"), ℳ)[1]
    inv_data = investment_data(mode)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, NoStartInvData)
    @test all(
        isapprox(EMI.capex(emi_inv_data, t_inv), 500 * dist_bgo_trd, rtol=1e-6)
    for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(1000)
    @test all(EMI.start_cap(mode, t_inv, emi_inv_data, :cap) == 50 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) ==
          ContinuousInvestment(FixedProfile(0), FixedProfile(1000))
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()

    # StartInvData, DiscreteInvestment, UnlimitedLife
    mode = filter(tm -> (tm.id == "Oslo_Bergen-lng_ship_100"), ℳ)[1]
    inv_data = investment_data(mode)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, StartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(200)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(500)
    @test all(EMI.start_cap(mode, t_inv, emi_inv_data, :cap) == 0 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) == DiscreteInvestment(FixedProfile(20))
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()

    # StartInvData, DiscreteInvestment, UnlimitedLife
    mode = filter(tm -> (tm.id == "Bergen_Trondheim-lng_ship_100"), ℳ)[1]
    inv_data = investment_data(mode)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, StartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(200)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(500)
    @test all(EMI.start_cap(mode, t_inv, emi_inv_data, :cap) == 0 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) == DiscreteInvestment(FixedProfile(20))
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()

    # StartInvData, SemiContinuousInvestment, UnlimitedLife
    mode = filter(tm -> (tm.id == "Oslo_Trondheim-ng_pipe_35"), ℳ)[1]
    inv_data = investment_data(mode)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, StartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(250)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(550)
    @test all(EMI.start_cap(mode, t_inv, emi_inv_data, :cap) == 25 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) ==
          SemiContinuousInvestment(FixedProfile(25), FixedProfile(150))
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()

    # StartInvData, SemiContinuousInvestment, UnlimitedLife
    mode = filter(tm -> (tm.id == "Oslo_Trondheim-ng_pipe_linepack"), ℳ)[1]
    inv_data = investment_data(mode)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, StartInvData)
    profile_capex = StrategicProfile(250*500 .+ [100, 90, 80, 70])
    @test all(EMI.capex(emi_inv_data, t_inv) == profile_capex[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(550)
    @test all(EMI.start_cap(mode, t_inv, emi_inv_data, :cap) == 25 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.min_add(emi_inv_data) == FixedProfile(25)
    @test EMI.max_add(emi_inv_data) == FixedProfile(150)
    profile_capex_offset = StrategicProfile([50, 40, 30, 20] .* 500 .+ 200)
    @test all(
        EMI.capex_offset(emi_inv_data, t_inv) ==
        profile_capex_offset[t_inv]
    for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()
end

# Map for the case_geo.yml file (anchor to elements id's)
default_to_tech::OrderedDict{String,Dict} = OrderedDict(
    "default_source_ng" => Dict(
        :ids => ["Berg_source_ng", "Trondheim_source_ng", "Oslo_source_ng"],
        :anchor => "default_source_ng",
        :id => "NGSource",
    ),
    "default_demand_el" => Dict(
        :ids => ["Berg_demand_el", "Trondheim_demand_el", "Oslo_demand_el"],
        :anchor => "default_demand_el",
        :id => "default_demand_el",
    ),
    "default_ccgt_ccs" => Dict(
        :ids => [
            "Berg_ng_ccgt_b",
            "Trondheim_ng_ccgt_b",
            "Trondheim_ng_ccgt_a",
            "Oslo_ng_ccgt_b",
            "Oslo_ng_ccgt_a",
        ],
        :anchor => "default_ccgt_ccs",
        :id => "default_ccgt_ccs",
    ),
    "default_direct" => Dict(
        :ids => [l.id for l ∈ get_links(case)],
        :anchor => "default_direct",
        :id => "direct_link",
    ),
    "default_region_a_techs" => Dict(
        :ids => ["Trondheim", "BGO"],
        :anchor => "default_region_a_techs",
        :id => "Trondheim",
    ),
    "default_region_b_techs" => Dict(
        :ids => ["Oslo"],
        :anchor => "default_region_b_techs",
        :id => "Oslo",
    ),
    "default_region_b_links" => Dict(
        :ids => ["Oslo"],
        :anchor => "default_region_b_links",
        :id => "Oslo",
    ),
)

default_map, default_regions = get_defaults(case)
test_create_input_files(
    case,
    modeltype,
    datafolder,
    "case_geo",
    GeoBaseCase,
    m,
    𝒯;
    default_map,
    default_to_tech,
    default_regions,
    optimizer=optimizer_scip,
    objective_addition=122.65494160912931,
)
