# Create a sample test case for the system
𝒯 = TwoLevel(4, 1, SimpleTimes(24, 1))
𝒯ᴵⁿᵛ = strategic_periods(𝒯)
m, case, modeltype =
    setup_case_model(datafolder, OperationalModel, 𝒯, BaseCase("case_base"))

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

# Subtypes of the abstract node types without a method of `create_single_node`
struct AvailabilityWithoutMethod <: EMB.Availability
    id::Any
    input::Vector{<:Resource}
    output::Vector{<:Resource}
end
AvailabilityWithoutMethod(id, 𝒫::Vector{<:Resource}) = AvailabilityWithoutMethod(id, 𝒫, 𝒫)
struct SourceWithoutMethod <: EMB.Source
    id::Any
    cap::TimeProfile
    opex_var::TimeProfile
    opex_fixed::TimeProfile
    output::Dict{<:Resource,<:Real}
    data::Vector{<:ExtensionData}
end
struct NetworkNodeWithoutMethod <: EMB.NetworkNode
    id::Any
    cap::TimeProfile
    opex_var::TimeProfile
    opex_fixed::TimeProfile
    input::Dict{<:Resource,<:Real}
    output::Dict{<:Resource,<:Real}
    data::Vector{<:ExtensionData}
end
struct SinkWithoutMethod <: EMB.Sink
    id::Any
    cap::TimeProfile
    penalty::Dict{Symbol,<:TimeProfile}
    input::Dict{<:Resource,<:Real}
    data::Vector{<:ExtensionData}
end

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

@testset "RefSource" begin
    # Check its type
    @test isa(source_ng, RefSource)

    # Check data transformation and values in node
    @test capacity(source_ng) == FixedProfile(1e12)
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
    @test process_emissions(em_data, co2) == FixedProfile(0.5)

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

    # Check data transformation and values in node bat_b
    @test capacity(level(bat_b)) == FixedProfile(30)
    @test opex_var(charge(bat_b)) == FixedProfile(0.1)

    # Check data transformation and values in node co2_storage
    @test capacity(charge(co2_storage)) == FixedProfile(15)
    @test capacity(level(co2_storage)) == FixedProfile(600)
    @test opex_var(charge(co2_storage)) == FixedProfile(9.1)
    @test opex_fixed(charge(co2_storage)) == FixedProfile(0.5)
end

@testset "RefSink" begin
    # Check the types
    @test isa(demand_el, RefSink)

    # Check data transformation and values in node demand_el
    prof = OperationalProfile([
        20, 20, 20, 20, 25, 30, 35, 35, 40, 40, 40, 40,
        40, 35, 35, 30, 25, 30, 35, 30, 25, 20, 20, 20,
    ])
    @test all(capacity(demand_el, t) == prof[t] for t ∈ 𝒯)
    @test surplus_penalty(demand_el) == FixedProfile(20)
    @test deficit_penalty(demand_el) == FixedProfile(1e6)
    @test inputs(demand_el) == Resource[power]
    @test inputs(demand_el, power) == 1
end

@testset "Node subtypes without method" begin
    # Create the case data of the case
    casedata, _ = EMInp.create_casedata(
        datafolder,
        OperationalModel,
        𝒯,
        BaseStoryline(),
        BaseCase("case_base"),
    )

    msg_start = "No method of `create_single_node` is defined for the node type "

    # An `Availability` subtype is created with the fields of a `GenAvailability`
    # - EMInp.create_single_node(node_type::Type{<:Availability}, id, node_data::Dict, case_data::AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
    msg =
        msg_start * "`AvailabilityWithoutMethod`. The node `av` is hence created with " *
        "the fields of a `GenAvailability`."
    av = @test_logs (:warn, msg) EMInp.create_single_node(
        AvailabilityWithoutMethod,
        "av",
        Dict("resources" => ["power"]),
        casedata,
        BaseStoryline(),
        modeltype,
    )
    @test isa(av, AvailabilityWithoutMethod)
    @test only(inputs(av)).id == "power"

    # A `Source` subtype is created with the fields of a `RefSource`
    # - EMInp.create_single_node(node_type::Type{<:Source}, id, node_data::Dict, case_data::AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
    node_data = Dict(
        "capacity" => 10,
        "OPEX_variable" => 1,
        "OPEX_fixed" => 0,
        "input" => Dict("power" => 1),
        "output" => Dict("power" => 1),
    )
    msg =
        msg_start * "`SourceWithoutMethod`. The node `src` is hence created with the " *
        "fields of a `RefSource`."
    src = @test_logs (:warn, msg) EMInp.create_single_node(
        SourceWithoutMethod,
        "src",
        node_data,
        casedata,
        BaseStoryline(),
        modeltype,
    )
    @test isa(src, SourceWithoutMethod)
    @test opex_var(src) == FixedProfile(1)

    # A `NetworkNode` subtype is created with the fields of a `RefNetworkNode`
    # - EMInp.create_single_node(node_type::Type{<:NetworkNode}, id, node_data::Dict, case_data::AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
    msg =
        msg_start * "`NetworkNodeWithoutMethod`. The node `nn` is hence created with " *
        "the fields of a `RefNetworkNode`."
    nn = @test_logs (:warn, msg) EMInp.create_single_node(
        NetworkNodeWithoutMethod,
        "nn",
        node_data,
        casedata,
        BaseStoryline(),
        modeltype,
    )
    @test isa(nn, NetworkNodeWithoutMethod)
    @test only(outputs(nn)).id == "power"

    # The reference types are created without a warning
    # - EMInp._warn_type(node_type::Type{<:EMB.Node}, ref_type::Type{<:EMB.Node}, id)
    @test_logs EMInp.create_single_node(
        RefSource,
        "src",
        node_data,
        casedata,
        BaseStoryline(),
        modeltype,
    )

    # A `Sink` subtype is created with the fields of a `RefSink`
    # - EMInp.create_single_node(node_type::Type{<:Sink}, id, node_data::Dict, case_data::AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
    node_data = Dict(
        "capacity" => 10,
        "penalty_surplus" => 0,
        "penalty_deficit" => 1e6,
        "input" => Dict("power" => 1),
    )
    msg =
        msg_start * "`SinkWithoutMethod`. The node `snk` is hence created with the " *
        "fields of a `RefSink`."
    snk = @test_logs (:warn, msg) EMInp.create_single_node(
        SinkWithoutMethod,
        "snk",
        node_data,
        casedata,
        BaseStoryline(),
        modeltype,
    )
    @test isa(snk, SinkWithoutMethod)
    @test capacity(snk) == FixedProfile(10)
    @test surplus_penalty(snk) == FixedProfile(0)
    @test only(inputs(snk)).id == "power"
end

@testset "GenAvailability" begin
    # The explicit GenAvailability node without `resources` should use all products
    @test isa(avail, GenAvailability)
    @test isempty(setdiff(𝒫, inputs(avail)))
    @test isempty(setdiff(inputs(avail), 𝒫))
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

default_to_tech::OrderedDict{String,Dict} = OrderedDict(
    "default_source_ng" => Dict(
        :ids => ["source_ng"],
        :anchor => "default_source_ng",
        :id => "NGSource",
    ),
    "default_demand_el" => Dict(
        :ids => ["demand_el"],
        :anchor => "default_demand_el",
        :id => "default_demand_el",
    ),
    "default_co2_storage" => Dict(
        :ids => ["co2_storage"],
        :anchor => "default_co2_storage",
        :id => "default_co2_storage",
    ),
    "default_ccgt_ccs" => Dict(
        :ids => ["ng_ccgt_a", "ng_ccgt_b", "ng_ccgt_c", "ng_ccgt_d", "ng_ccgt_e"],
        :anchor => "default_ccgt_ccs",
        :id => "default_ccgt_ccs",
    ),
    "default_battery" => Dict(
        :ids => ["battery_a", "battery_b"],
        :anchor => "default_battery",
        :id => "default_battery",
    ),
    "default_direct" => Dict(
        :ids => [l.id for l ∈ get_links(case)],
        :anchor => "default_direct",
        :id => "direct_link",
    ),
)
test_create_input_files(
    case,
    modeltype,
    datafolder,
    "case_base",
    BaseCase,
    m,
    𝒯;
    default_to_tech,
)
