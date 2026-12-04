# Create a sample test case for the system
𝒯 = TwoLevel(4, 1, SimpleTimes(24, 1))
storyline = RefStoryline("storyline")
𝒯ᴵⁿᵛ = strategic_periods(𝒯)
m, case, modeltype =
    setup_case_model(datafolder, OperationalModel, 𝒯, storyline, BaseCase("case_base"))

# Run and solve the model
set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

# Extract the required values fom the model
𝒫 = get_products(case)
𝒩 = get_nodes(case)
ℒ = get_links(case)
coal = filter(p -> p.id == "coal", 𝒫)[1]
power = filter(p -> p.id == "power", 𝒫)[1]
ng = filter(p -> p.id == "ng", 𝒫)[1]
co2 = filter(p -> p.id == "CO2", 𝒫)[1]

# Extract the individual nodes
avail = filter(n -> n.id == "availability", 𝒩)[1]
source_ng = filter(n -> n.id == "source_ng", 𝒩)[1]
ng_ccgt_a = filter(n -> n.id == "ng_ccgt_a", 𝒩)[1]
ng_ccgt_b = filter(n -> n.id == "ng_ccgt_b", 𝒩)[1]
ng_ccgt_c = filter(n -> n.id == "ng_ccgt_c", 𝒩)[1]
ng_ccgt_d = filter(n -> n.id == "ng_ccgt_d", 𝒩)[1]
ng_ccgt_e = filter(n -> n.id == "ng_ccgt_e", 𝒩)[1]
bat_a = filter(n -> n.id == "battery_a", 𝒩)[1]
bat_b = filter(n -> n.id == "battery_b", 𝒩)[1]
demand_el = filter(n -> n.id == "demand_el", 𝒩)[1]
source_coal = filter(n -> n.id == "source_coal", 𝒩)[1]
demand_coal = filter(n -> n.id == "demand_coal", 𝒩)[1]
co2_storage = filter(n -> n.id == "co2_storage", 𝒩)[1]

@testset "Original data" begin
    @testset "Resource" begin
        # Check the type of the resources
        @test isa(coal, ResourceCarrier)
        @test isa(power, ResourceCarrier)
        @test isa(ng, ResourceEmit)
        @test isa(co2, ResourceEmit)

        # Check data transformation and values in resources
        @test co2_int(coal) == 0.35
        @test co2_int(power) == 0.0
        @test co2_int(ng) == 0.2
        @test co2_int(co2) == 1.0
    end
    @testset "RefSource" begin
        # Check its type
        @test isa(source_ng, RefSource)

        # Check data transformation and values in node
        # @test capacity(source_ng) == FixedProfile(1e12)
        @test opex_var(source_ng) == FixedProfile(30)
        @test opex_fixed(source_ng) == FixedProfile(0)
        @test outputs(source_ng) == Resource[ng]
        @test outputs(source_ng, ng) == 1
    end

    @testset "RefNetworkNode and EmissionsData" begin
        # Check the types
        @test isa(ng_ccgt_a, RefNetworkNode)
        @test isa(ng_ccgt_b, RefNetworkNode)
        @test isa(ng_ccgt_c, RefNetworkNode)
        @test isa(ng_ccgt_d, RefNetworkNode)
        @test isa(ng_ccgt_e, RefNetworkNode)

        # Check data transformation and values in node ng_ccgt_a
        @test capacity(ng_ccgt_a) == FixedProfile(25)
        @test opex_var(ng_ccgt_a) == FixedProfile(5.5)
        @test opex_fixed(ng_ccgt_a) == FixedProfile(0.5)
        @test inputs(ng_ccgt_a) == Resource[ng]
        @test inputs(ng_ccgt_a, ng) == 2
        @test isempty(setdiff(outputs(ng_ccgt_a), Resource[power, co2]))
        @test isempty(setdiff(Resource[power, co2], outputs(ng_ccgt_a)))
        @test outputs(ng_ccgt_a, power) == 1
        @test outputs(ng_ccgt_a, co2) == 1
        em_data = filter(data -> isa(data, EmissionsData), node_data(ng_ccgt_a))[1]
        @test isa(em_data, CaptureEnergyEmissions)
        @test co2_capture(em_data) == 0.9

        # Check data transformation and values in node ng_ccgt_b
        prof = StrategicProfile([10, 15, 20, 30])
        @test all(capacity(ng_ccgt_b, t_inv) == prof[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ)
        em_data = filter(data -> isa(data, EmissionsData), node_data(ng_ccgt_b))[1]
        @test isa(em_data, EmissionsEnergy)

        # Check data transformation and values in node ng_ccgt_c
        em_data = filter(data -> isa(data, EmissionsData), node_data(ng_ccgt_c))[1]
        @test isa(em_data, CaptureProcessEnergyEmissions)
        @test co2_capture(em_data) == 0.9
        @test process_emissions(em_data, co2) == FixedProfile(1)

        # Check data transformation and values in node ng_ccgt_d
        em_data = filter(data -> isa(data, EmissionsData), node_data(ng_ccgt_d))[1]
        @test isa(em_data, CaptureProcessEmissions)
        @test co2_capture(em_data) == 0.9
        # @test process_emissions(em_data, co2) == FixedProfile(0.5)

        # Check data transformation and values in node ng_ccgt_e
        em_data = filter(data -> isa(data, EmissionsData), node_data(ng_ccgt_e))[1]
        @test isa(em_data, EmissionsProcess)
        @test process_emissions(em_data, co2) == FixedProfile(0.5)
    end

    @testset "RefStorage" begin
        # Check the types
        @test isa(bat_a, RefStorage{CyclicStrategic})
        @test isa(charge(bat_a), StorCapOpexVar)
        @test isa(level(bat_a), StorCapOpexFixed)
        @test isa(bat_b, RefStorage{CyclicRepresentative})
        @test isa(charge(bat_b), StorOpexVar)
        @test isa(level(bat_b), StorCap)
        @test isa(co2_storage, RefStorage{AccumulatingEmissions})
        @test isa(charge(co2_storage), StorCapOpex)
        @test isa(level(co2_storage), StorCap)

        # Check data transformation and values in node bat_a
        @test capacity(charge(bat_a)) == FixedProfile(15)
        @test capacity(level(bat_a)) == FixedProfile(30)
        @test opex_var(charge(bat_a)) == FixedProfile(0.1)
        @test opex_fixed(level(bat_a)) == FixedProfile(2)
        @test storage_resource(bat_a) == power
        @test inputs(bat_a) == Resource[power]
        @test inputs(bat_a, power) == 1
        @test outputs(bat_a) == Resource[power]
        @test outputs(bat_a, power) == 0.95
    end

    @testset "RefSink" begin
        # Check the types
        @test isa(demand_el, RefSink)

        # Check data transformation and values in node demand_el
        # prof = OperationalProfile([
        #     20, 20, 20, 20, 25, 30, 35, 35, 40, 40, 40, 40,
        #     40, 35, 35, 30, 25, 30, 35, 30, 25, 20, 20, 20,
        # ])
        # @test all(capacity(demand_el, t) == prof[t] for t ∈ 𝒯)
        @test surplus_penalty(demand_el) == FixedProfile(20)
        @test deficit_penalty(demand_el) == FixedProfile(1e6)
        @test inputs(demand_el) == Resource[power]
        @test inputs(demand_el, power) == 1
    end

    @testset "Links" begin
        # Check the number of links and their types
        @test length(ℒ) == 19
        @test all(isa(l, Direct) for l ∈ ℒ)
        @test all(isa(formulation(l), Linear) for l ∈ ℒ)

        # Test the link connections
        @test length(findall(x -> x.to == avail || x.from == avail, ℒ)) == 18
        @test length(findall(x -> x.to == source_ng || x.from == source_ng, ℒ)) == 1
        @test length(findall(x -> x.to == ng_ccgt_a || x.from == ng_ccgt_a, ℒ)) == 2
        @test length(findall(x -> x.to == ng_ccgt_b || x.from == ng_ccgt_b, ℒ)) == 2
        @test length(findall(x -> x.to == demand_el || x.from == demand_el, ℒ)) == 1
        @test length(findall(x -> x.to == bat_a || x.from == bat_a, ℒ)) == 2
        @test length(findall(x -> x.to == bat_b || x.from == bat_b, ℒ)) == 2
        @test length(findall(x -> x.to == ng_ccgt_c || x.from == ng_ccgt_c, ℒ)) == 2
        @test length(findall(x -> x.to == ng_ccgt_d || x.from == ng_ccgt_d, ℒ)) == 2
        @test length(findall(x -> x.to == ng_ccgt_e || x.from == ng_ccgt_e, ℒ)) == 2
        @test length(findall(x -> x.to == source_coal || x.from == source_coal, ℒ)) == 1
        @test length(findall(x -> x.to == demand_coal || x.from == demand_coal, ℒ)) == 1
        @test length(findall(x -> x.to == co2_storage || x.from == co2_storage, ℒ)) == 2
    end

    @testset "OperationalModel" begin
        # Check the model type
        @test isempty(setdiff([ng, co2], keys(emission_limit(modeltype))))
        @test isempty(setdiff(keys(emission_limit(modeltype)), [ng, co2]))
        @test emission_limit(modeltype, ng).val == 1e6
        prof = StrategicProfile([450, 400, 350, 300])
        @test all(
            emission_limit(modeltype, co2, t_inv) == prof[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ
        )

        @test isempty(setdiff([ng, co2], keys(emission_price(modeltype))))
        @test isempty(setdiff(keys(emission_price(modeltype)), [ng, co2]))
        @test emission_price(modeltype, ng).val == 0
        prof = StrategicProfile([30, 60, 100, 150])
        @test all(
            emission_price(modeltype, co2, first(t_inv)) == prof[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ
        )
    end
end

@testset "Updated data" begin
    @testset "RefSource" begin
        # Check data transformation and values in node
        @test capacity(source_ng) == FixedProfile(1e6)
    end

    @testset "RefNetworkNode and EmissionsData" begin
        # Check data transformation and values in node ng_ccgt_b
        @test opex_fixed(ng_ccgt_b) == FixedProfile(10)

        # Check data transformation and values in node ng_ccgt_d
        em_data = filter(data -> isa(data, EmissionsData), node_data(ng_ccgt_d))[1]
        @test isa(em_data, CaptureProcessEmissions)
        @test co2_capture(em_data) == 0.9
        @test process_emissions(em_data, co2) == FixedProfile(0.6)
    end

    @testset "RefSink" begin
        # Check the types
        @test isa(demand_el, RefSink)

        # Check data transformation and values in node demand_el
        prof = OperationalProfile([
            20, 20, 20, 20, 25, 30, 35, 35, 40, 40, 40, 40,
            40, 35, 35, 30, 60, 30, 35, 30, 25, 20, 20, 20,
        ])
        @test all(capacity(demand_el, t) == prof[t] for t ∈ 𝒯)
    end
end

@testset "Storyline configuration" begin
    # An unsupported value results in an error
    msg =
        "The storyline configuration `Deep` is not supported. Please use `normal` or " *
        "`deep` in the file `storyline_config.yml`."
    @test_throws ArgumentError(msg) EMInp.StoryConfig("Deep")
end

@testset "Merging of files" begin
    # Create a default text with comments, values including spaces and colons, and keys
    # contained in other keys, and a storyline text with a key missing in the default text
    txt_def = """
        default_tech: &default_tech
          type: RefSource # R&D costs, see <<: below
          name: power plant 1
          time: "10:30"
          capacity: 10
        default_tech_large: &default_tech_large
          capacity: 100
        techs:
        # Unaligned comment
          tech_1 : # Comment
            <<: *default_tech
            capacity: 20
          tech_2:
            <<: *default_tech
        """
    txt_story = "techs:\n  tech_1:\n    capacity: 30\n  tech_3:\n    capacity: 5\n"

    # Test the deep merge
    msg =
        "The key `techs.tech_3.capacity` of the storyline is not present in the file in " *
        "`Default`. Its value is hence ignored."
    deep = EMInp.DeepConfig()
    merged = YAML.load(@test_logs (:warn, msg) EMInp.merge_yaml(txt_def, txt_story, deep))
    @test merged["techs"]["tech_1"]["capacity"] == 30
    @test merged["techs"]["tech_1"]["name"] == "power plant 1"
    @test merged["techs"]["tech_1"]["time"] == "10:30"
    @test merged["techs"]["tech_2"]["capacity"] == 10
    @test !haskey(merged["techs"], "tech_3")

    # Test the normal merge with keys contained in other keys
    merged = YAML.load(EMInp.merge_yaml(txt_def, txt_story, EMInp.NormalConfig()))
    @test merged["default_tech"]["capacity"] == 10
    @test merged["default_tech_large"]["capacity"] == 100

    # Test that the merge of texts with CRLF line endings equals the merge with LF
    txt_def_crlf = replace(txt_def, "\n" => "\r\n")
    txt_story_crlf = replace(txt_story, "\n" => "\r\n")
    @test EMInp.merge_yaml(txt_def_crlf, txt_story_crlf, EMInp.NormalConfig()) ==
          EMInp.merge_yaml(txt_def, txt_story, EMInp.NormalConfig())
    @test (@test_logs (:warn, msg) EMInp.merge_yaml(txt_def_crlf, txt_story_crlf, deep)) ==
          (@test_logs (:warn, msg) EMInp.merge_yaml(txt_def, txt_story, deep))

    # Values that an element only inherits through `<<:` cannot be changed by a storyline
    txt_story = "techs:\n  tech_2:\n    capacity: 30\n"
    msg =
        "The key `techs.tech_2.capacity` of the storyline is not present in the file in " *
        "`Default`. Its value is hence ignored."
    merged = YAML.load(@test_logs (:warn, msg) EMInp.merge_yaml(txt_def, txt_story, deep))
    @test merged["techs"]["tech_2"]["capacity"] == 10

    # Anchors of single values result in an error naming the file
    file = "global_data.yml"
    msg =
        "The key `capacity` with the anchor `&capacity 10` is not present in the merged " *
        "file `$(file)`."
    txt_def = "capacity: &capacity 10\n"
    txt_story = "capacity: 20\n"
    @test_throws ArgumentError(msg) EMInp.merge_yaml(txt_def, txt_story, deep; file)
end
