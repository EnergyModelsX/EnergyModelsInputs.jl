# Create a sample test case for the system
𝒯 = TwoLevel(4, 1, SimpleTimes(24, 1))
𝒯ᴵⁿᵛ = strategic_periods(𝒯)
m, case, modeltype =
    setup_case_model(datafolder, OperationalModel, 𝒯, GeoBaseCase("case_geo"))

# Run and solve the model
set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL
@test objective_value(m) ≈ -1.575214246e8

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
avail_bgo = filter(n -> occursin("Berg_availability", n.id), 𝒩)[1]
Trondheim = filter(a -> a.name == "Trondheim", 𝒜)[1]
avail_trd = filter(n -> occursin("Trondheim_availability", n.id), 𝒩)[1]
Oslo = filter(a -> a.name == "Oslo", 𝒜)[1]
avail_osl = filter(n -> occursin("Oslo_availability", n.id), 𝒩)[1]

osl_trd = filter(l -> (l.from == Oslo) && (l.to == Trondheim), ℒᵗʳᵃⁿˢ)[1]
osl_bgo = filter(l -> (l.from == Oslo) && (l.to == Bergen), ℒᵗʳᵃⁿˢ)[1]
bgo_trd = filter(l -> (l.from == Bergen) && (l.to == Trondheim), ℒᵗʳᵃⁿˢ)[1]

dist_bgo_trd = EMInp.Distances.haversine(
    (Bergen.lon, Bergen.lat), (Trondheim.lon, Trondheim.lat), 6372.8,
)

@testset "Number of elements" begin
    @test length(𝒜) == 3
    @test length(𝒩) == 17
    @test length(ℒ) == 19
    @test length(ℒᵗʳᵃⁿˢ) == 3
    @test length(ℳ) == 6

    # The first value is the number of nodes connected to and including the availability
    # node, the second value is the number of links
    @test length.(nodes_in_area(Bergen, ℒ)) == (5, 6)
    @test length.(nodes_in_area(Trondheim, ℒ)) == (5, 6)
    @test length.(nodes_in_area(Oslo, ℒ)) == (5, 6)

    # The number of links and nodes in the area Oslo are increased due to the the decoupled
    # links
    @test length(findall(l -> occursin("Oslo", l.id), ℒ)) == 7
    @test length(findall(n -> occursin("Oslo", n.id), 𝒩)) == 7
end

@testset "Area and availability" begin
    # Check the type of the areas
    @test isa(Bergen, RefArea)
    @test isa(Trondheim, RefArea)
    @test isa(Oslo, LimitedExchangeArea)

    # Check data transformation and values in areas
    @test Bergen.id == "BGO"
    @test Bergen.lat == 60.389
    @test Bergen.lon == 5.334
    @test availability_node(Bergen) == avail_bgo
    @test isa(availability_node(Bergen), GeoAvailability)
    @test Trondheim.id == "Trondheim"
    @test Trondheim.lat == 63.437
    @test Trondheim.lon == 10.398
    @test availability_node(Trondheim) == avail_trd
    @test isa(availability_node(Trondheim), GeoAvailability)
    @test Oslo.id == "Oslo"
    @test Oslo.lat == 59.921
    @test Oslo.lon == 10.751
    @test availability_node(Oslo) == avail_osl
    @test isa(availability_node(Oslo), GeoAvailability)
    prof = StrategicProfile([100, 100, 100, 100])
    @test all(exchange_limit(Oslo, power, t_inv) == prof[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test all(exchange_limit(Oslo, ng, t_inv) == prof[t_inv]*2 for t_inv ∈ 𝒯ᴵⁿᵛ)

    # Check that not all resources are included in the availability nodes
    @test isempty(setdiff([power, ng, co2], inputs(avail_bgo)))
    @test isempty(setdiff(inputs(avail_bgo), [power, ng, co2]))
    @test isempty(setdiff([power, ng, co2], inputs(avail_trd)))
    @test isempty(setdiff(inputs(avail_trd), [power, ng, co2]))
    @test isempty(setdiff([power, ng, co2], inputs(avail_osl)))
    @test isempty(setdiff(inputs(avail_osl), [power, ng, co2]))
end

@testset "Transmission" begin
    # Check the type of the transmission corridors
    @test isa(osl_trd, Transmission)
    @test isa(osl_bgo, Transmission)
    @test isa(bgo_trd, Transmission)
end

@testset "TransmissionMode" begin
    @testset "RefStatic" begin
        # Extract the individual transmission modes and check their types
        mode_1 = filter(tm -> (tm.id == "Oslo_Bergen-powerline_osl_bgo"), ℳ)[1]
        mode_2 = filter(tm -> (tm.id == "Bergen_Trondheim-power_line_50"), ℳ)[1]
        @test isa(mode_1, RefStatic)
        @test isa(mode_2, RefStatic)

        # Check data transformation and values in the transmission modes
        @test map_trans_resource(mode_1) == power
        @test capacity(mode_1) == FixedProfile(50)
        @test loss(mode_1) == FixedProfile(0.001)
        @test opex_var(mode_1) == FixedProfile(0)
        @test opex_fixed(mode_1) == FixedProfile(2)
        @test directions(mode_1) == 2

        @test map_trans_resource(mode_2) == power
        @test capacity(mode_2) == FixedProfile(50)
        @test loss(mode_2)[first(𝒯)] ≈ 0.0001 * dist_bgo_trd atol=1e-6
        @test opex_var(mode_2) == FixedProfile(0)
        @test opex_fixed(mode_2) == FixedProfile(2)
        @test directions(mode_2) == 2
    end
    @testset "RefDynamic" begin
        # Extract the individual transmission modes and check their types
        mode_1 = filter(tm -> (tm.id == "Oslo_Bergen-lng_ship_100"), ℳ)[1]
        mode_2 = filter(tm -> (tm.id == "Bergen_Trondheim-lng_ship_100"), ℳ)[1]
        @test isa(mode_1, RefDynamic)
        @test isa(mode_2, RefDynamic)

        # Check data transformation and values in the transmission modes
        @test map_trans_resource(mode_1) == ng
        @test capacity(mode_1) == FixedProfile(100)
        @test loss(mode_1) == FixedProfile(0.05)
        @test opex_var(mode_1) == FixedProfile(0)
        @test opex_fixed(mode_1) == FixedProfile(2)
        @test directions(mode_1) == 1

        @test map_trans_resource(mode_2) == ng
        @test capacity(mode_2) == FixedProfile(100)
        @test loss(mode_2)[first(𝒯)] ≈ 0.05
        @test opex_var(mode_2) == FixedProfile(0)
        @test opex_fixed(mode_2) == FixedProfile(2)
        @test directions(mode_2) == 1
    end
    @testset "PipeSimple" begin
        # Extract the individual transmission mode and check its type
        mode = filter(tm -> (tm.id == "Oslo_Trondheim-ng_pipe_35"), ℳ)[1]
        @test isa(mode, PipeSimple)

        # Check data transformation and values in the transmission mode
        @test inputs(mode) == Resource[ng, power]
        @test outputs(mode) == Resource[ng]
        @test consumption_rate(mode) == FixedProfile(0.01)
        @test capacity(mode) == FixedProfile(35)
        @test loss(mode) == FixedProfile(0.01)
        @test opex_var(mode) == FixedProfile(0)
        @test opex_fixed(mode) == FixedProfile(2)
    end
    @testset "PipeLinepackSimple" begin
        # Extract the individual transmission mode and check its type
        mode = filter(tm -> (tm.id == "Oslo_Trondheim-ng_pipe_linepack"), ℳ)[1]
        @test isa(mode, PipeLinepackSimple)

        # Check data transformation and values in the transmission mode
        @test inputs(mode) == Resource[ng, power]
        @test outputs(mode) == Resource[ng]
        @test consumption_rate(mode) == FixedProfile(0.01)
        @test capacity(mode) == FixedProfile(0)
        @test loss(mode) == FixedProfile(0)
        @test opex_var(mode) == FixedProfile(0)
        @test opex_fixed(mode) == FixedProfile(2)
        @test energy_share(mode) == 0.05
    end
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
    objective_addition=140.0,
)

# Also test with empty regions.yml, techs.yml and transmission_modes.yml files
test_create_input_files(
    case,
    modeltype,
    datafolder,
    "case_geo",
    GeoBaseCase,
    m,
    𝒯;
    objective_addition=140.0,
)
