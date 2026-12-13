# Declare all resources of the case
co2 = ResourceEmit("CO₂", 1.0)
power = ResourceCarrier("Power", 0.0)
heat = TestResource("Heat", 0.0, 70.0)

# Methods of the test types as an extension of another package defines them
function EMInp.create_single_resource(
    res_type::Type{TestResource},
    p_data::Dict,
    dir_data::String,
    id,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    case_type::EMInp.AbstractInputCase,
)
    return TestResource(id, p_data["co2_intensity"], p_data["temperature"])
end
function EMInp.input_map(::TestResource)
    return OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "co2_intensity" => co2_int,
        "temperature" => x -> x.temperature,
    )
end
function EMInp.create_emission_data(
    data_type::Type{TestCaptureData},
    element_type,
    node_data::Dict,
    case_data::EMInp.AbstractCaseData,
    modeltype::EnergyModel,
)
    return TestCaptureData(node_data["emissions_CO2_capture"])
end
EMInp._warn_type(::Type{TestSource}, ::Type{RefSource}, ::Any) = nothing
function EMInp.create_single_node(
    node_type::Type{TestNetworkNode},
    id,
    node_data::Dict,
    case_data::EMInp.AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)
    return TestNetworkNode(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        node_data["loss_factor"],
        create_data(node_type, node_data, case_data, modeltype),
    )
end
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::TestNetworkNode)
    map["loss_factor"] = x -> x.loss_factor
end
function EMInp.create_single_node(
    node_type::Type{TestStorage},
    id,
    node_data::Dict,
    case_data::EMInp.AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)
    behavior = EMInp.map_type(EMInp.STORAGEBEHAVIOR_MAP, node_data, "storage_behavior")
    return TestStorage{behavior}(
        id,
        get_stor_params("charge", node_data, dir_data, 𝒯, storyline),
        get_stor_params("level", node_data, dir_data, 𝒯, storyline),
        get_stor_params("discharge", node_data, dir_data, 𝒯, storyline),
        match_resource(node_data["resource_stored"], 𝒫),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        node_data["level_init"],
        create_data(node_type, node_data, case_data, modeltype),
    )
end
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::TestStorage)
    map["level_init"] = x -> x.level_init
end
function EMInp.create_single_link(
    link_type::Type{TestLink},
    from::EMB.Node,
    to::EMB.Node,
    link_data::Dict,
    case_data::EMInp.AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    form = EMInp.map_type(EMInp.LINK_MAP, link_data, "formulation")
    return TestLink(string(from.id, "-", to.id), from, to, form(), link_data["loss"])
end
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::TestLink)
    map["formulation"] = x -> nameof(typeof(formulation(x)))
    map["loss"] = x -> x.loss
end
const TEST_ELEMENT_MAP = Dict{String,Any}("TestElementA" => TestElementA)
EMInp.element_type_map(::Type{<:TestElement}) = TEST_ELEMENT_MAP
EMInp.element_accessor(::Type{<:TestElement}) = get_test_elements
get_test_elements(𝒳ᵛᵉᶜ::Vector{Vector}) =
    filter(el -> isa(el, Vector{<:TestElement}), 𝒳ᵛᵉᶜ)[1]

# Create the elements, the case data, and the case
𝒯 = TwoLevel(2, 1, SimpleTimes(4, 1))
𝒫 = [co2, power, heat]
modeltype = OperationalModel(
    Dict(co2 => FixedProfile(100)),
    Dict(co2 => FixedProfile(10)),
    co2,
)
case_data = EMInp.CaseData(𝒯, 𝒫, modeltype)
src = TestSource(
    "src",
    FixedProfile(10),
    FixedProfile(2),
    FixedProfile(1),
    Dict(power => 1),
    ExtensionData[],
)
tnn = TestNetworkNode(
    "tnn",
    FixedProfile(8),
    FixedProfile(1),
    FixedProfile(0),
    Dict(power => 1),
    Dict(heat => 0.9),
    0.5,
    ExtensionData[TestCaptureData(0.9)],
)
stor = TestStorage{CyclicStrategic}(
    "stor",
    StorCapOpexVar(FixedProfile(5), FixedProfile(1)),
    StorCap(FixedProfile(20)),
    StorCapOpexFixed(FixedProfile(4), FixedProfile(2)),
    heat,
    Dict(heat => 1),
    Dict(heat => 1),
    0.25,
    ExtensionData[],
)
stor_def_ref = TestStorageDefault{CyclicStrategic}(
    "stor_def",
    StorCapOpexVar(FixedProfile(5), FixedProfile(1)),
    StorCap(FixedProfile(20)),
    heat,
    Dict(heat => 1),
    Dict(heat => 1),
    ExtensionData[],
)
snk = RefSink(
    "snk",
    FixedProfile(4),
    Dict(:surplus => FixedProfile(0), :deficit => FixedProfile(100)),
    Dict(heat => 1),
)
𝒩 = [src, tnn, stor, snk]
ℒ = [
    TestLink("src-tnn", src, tnn, Linear(), 0.1),
    Direct("tnn-stor", tnn, stor, Linear()),
    Direct("stor-snk", stor, snk, Linear()),
]
case = Case(𝒯, 𝒫, [𝒩, ℒ])

# Function for comparing all fields of two elements, except for the fields `skip`
same_fields(a, b; skip=()) =
    all(getproperty(a, f) == getproperty(b, f) for f ∈ fieldnames(typeof(a)) if f ∉ skip)

# Register the test types in the maps and remove them after the tests
EMInp.RESOURCE_MAP["TestResource"] = TestResource
EMInp.EMISSIONSDATA_MAP["TestCaptureData"] = TestCaptureData
EMInp.NODE_MAP["TestSource"] = TestSource
EMInp.NODE_MAP["TestNetworkNode"] = TestNetworkNode
EMInp.NODE_MAP["TestStorage"] = TestStorage
EMInp.NODE_MAP["TestStorageDefault"] = TestStorageDefault
EMInp.LINK_MAP["TestLink"] = TestLink
EMInp.ELEMENT_MAP["TestElement"] = TestElement
try
    @testset "Reading" begin
        # Test that a new resource is created through its own method
        # - EMInp.create_single_resource(res_type::Type{TestResource}, p_data::Dict, dir_data::String, id, 𝒯::TimeStructure, storyline::AbstractStoryline, case_type::EMInp.AbstractInputCase)
        p_data = Dict(
            "type" => "TestResource",
            "co2_intensity" => 0.0,
            "temperature" => 70.0,
        )
        res_type = EMInp.map_type(EMInp.RESOURCE_MAP, p_data, "type")
        args = (p_data, "", "Heat", 𝒯, BaseStoryline(), BaseCase("case"))
        @test EMInp.create_single_resource(res_type, args...) == heat

        # Test that a node type with the fields of the reference type is created without a
        # warning through the method of the abstract type
        # - EMInp.create_single_node(node_type::Type{<:Source}, id, node_data::Dict, case_data::AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
        # - EMInp._warn_type(::Type{TestSource}, ::Type{RefSource}, ::Any)
        node_data = Dict(
            "type" => "TestSource",
            "capacity" => 10,
            "OPEX_variable" => 2,
            "OPEX_fixed" => 1,
            "output" => Dict("Power" => 1),
        )
        node_type = EMInp.map_type(EMInp.NODE_MAP, node_data, "type")
        args = ("src", node_data, case_data, BaseStoryline(), modeltype)
        src_read = @test_logs EMInp.create_single_node(node_type, args...)
        @test isa(src_read, TestSource)
        @test same_fields(src_read, src)

        # Test that a new node and new emission data are created through their own methods
        # - EMInp.create_single_node(node_type::Type{TestNetworkNode}, id, node_data::Dict, case_data::EMInp.AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
        # - EMInp.create_emission_data(data_type::Type{TestCaptureData}, element_type, node_data::Dict, case_data::EMInp.AbstractCaseData, modeltype::EnergyModel)
        node_data = Dict(
            "type" => "TestNetworkNode",
            "capacity" => 8,
            "OPEX_variable" => 1,
            "OPEX_fixed" => 0,
            "input" => Dict("Power" => 1),
            "output" => Dict("Heat" => 0.9),
            "loss_factor" => 0.5,
            "additional_data" => ["EmissionsData"],
            "emissions_type" => "TestCaptureData",
            "emissions_CO2_capture" => 0.9,
        )
        node_type = EMInp.map_type(EMInp.NODE_MAP, node_data, "type")
        args = ("tnn", node_data, case_data, BaseStoryline(), modeltype)
        tnn_read = EMInp.create_single_node(node_type, args...)
        @test same_fields(tnn_read, tnn)

        # Test that a new storage node is created through its own method
        # - EMInp.create_single_node(node_type::Type{TestStorage}, id, node_data::Dict, case_data::EMInp.AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
        node_data = Dict(
            "type" => "TestStorage",
            "storage_behavior" => "CyclicStrategic",
            "charge_parameters_type" => "StorCapOpexVar",
            "charge_capacity" => 5,
            "charge_OPEX_variable" => 1,
            "level_parameters_type" => "StorCap",
            "level_capacity" => 20,
            "discharge_parameters_type" => "StorCapOpexFixed",
            "discharge_capacity" => 4,
            "discharge_OPEX_fixed" => 2,
            "resource_stored" => "Heat",
            "input" => Dict("Heat" => 1),
            "output" => Dict("Heat" => 1),
            "level_init" => 0.25,
        )
        node_type = EMInp.map_type(EMInp.NODE_MAP, node_data, "type")
        args = ("stor", node_data, case_data, BaseStoryline(), modeltype)
        stor_read = EMInp.create_single_node(node_type, args...)
        @test typeof(stor_read) == typeof(stor)
        @test same_fields(stor_read, stor)

        # Test that a storage type without its own method is created as its own type with
        # the fields of a `RefStorage` and a warning
        # - EMInp.create_single_node(node_type::Type{<:Storage}, id, node_data::Dict, case_data::AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
        node_data = Dict(
            "type" => "TestStorageDefault",
            "storage_behavior" => "CyclicStrategic",
            "charge_parameters_type" => "StorCapOpexVar",
            "charge_capacity" => 5,
            "charge_OPEX_variable" => 1,
            "level_parameters_type" => "StorCap",
            "level_capacity" => 20,
            "resource_stored" => "Heat",
            "input" => Dict("Heat" => 1),
            "output" => Dict("Heat" => 1),
        )
        node_type = EMInp.map_type(EMInp.NODE_MAP, node_data, "type")
        args = ("stor_def", node_data, case_data, BaseStoryline(), modeltype)
        msg =
            "No method of `create_single_node` is defined for the node type " *
            "`TestStorageDefault`. The node `stor_def` is hence created with the " *
            "fields of a `RefStorage`."
        stor_def = @test_logs (:warn, msg) EMInp.create_single_node(node_type, args...)
        @test isa(stor_def, TestStorageDefault{CyclicStrategic})
        @test same_fields(stor_def, stor_def_ref)

        # Test that a new link is created through its own method
        # - EMInp.create_single_link(link_type::Type{TestLink}, from::EMB.Node, to::EMB.Node, link_data::Dict, case_data::EMInp.AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)
        link_data = Dict(
            "type" => "TestLink",
            "from" => "src",
            "to" => "tnn",
            "formulation" => "Linear",
            "loss" => 0.1,
        )
        link_type = EMInp.map_type(EMInp.LINK_MAP, link_data, "type")
        args = (src, tnn, link_data, case_data, BaseStoryline(), modeltype)
        @test same_fields(EMInp.create_single_link(link_type, args...), ℒ[1])

        # Test that a new element supertype is found with its type map and accessor
        # - EMInp.element_type_map(::Type{<:TestElement})
        # - EMInp.element_accessor(::Type{<:TestElement})
        el_type = EMInp.map_type(EMInp.ELEMENT_MAP, Dict("element" => "TestElement"), "element")
        @test el_type == TestElement
        el_map = EMInp.element_type_map(el_type)
        @test EMInp.map_type(el_map, "TestElementA", "element_type") == TestElementA
        𝒳ᵛᵉᶜ = Vector[𝒩, ℒ, [TestElementA("a")]]
        @test EMInp.element_accessor(el_type)(𝒳ᵛᵉᶜ) == 𝒳ᵛᵉᶜ[3]
    end

    @testset "Writing" begin
        # Extensions of other packages use `OrderedDict` through `EnergyModelsInputs` in
        # their methods of `input_map` and `add_additional_fields!`
        @test EMInp.OrderedCollections.OrderedDict === OrderedCollections.OrderedDict

        # Write the input files of the case and read them again
        # - EMInp.input_map(::TestResource)
        # - EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::TestNetworkNode)
        # - EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::TestStorage)
        # - EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::TestLink)
        dir_write = mktempdir()
        create_input_files(case, modeltype, dir_write; casename="case_ext")
        case_read, _ = setup_case(dir_write, OperationalModel, 𝒯, BaseCase("case_ext"))
        𝒩ʳ = get_nodes(case_read)
        ℒʳ = get_links(case_read)

        # Test that the resource is written with its additional field
        heat_read = fetch_element(get_products(case_read), "Heat")
        @test heat_read == heat

        # Test that the nodes are written with their additional fields and data
        @test same_fields(fetch_element(𝒩ʳ, "src"), src)
        @test same_fields(fetch_element(𝒩ʳ, "tnn"), tnn)
        stor_read = fetch_element(𝒩ʳ, "stor")
        @test typeof(stor_read) == typeof(stor)
        @test same_fields(stor_read, stor)
        @test same_fields(fetch_element(𝒩ʳ, "snk"), snk)

        # Test that the links are written with their additional fields
        @test length(ℒʳ) == length(ℒ)
        for l ∈ ℒ
            l_read = fetch_element(ℒʳ, l.id)
            @test typeof(l_read) == typeof(l)
            @test (l_read.from.id, l_read.to.id) == (l.from.id, l.to.id)
            @test same_fields(l_read, l; skip=(:from, :to))
        end
        rm(dir_write; recursive=true)
    end
finally
    delete!(EMInp.RESOURCE_MAP, "TestResource")
    delete!(EMInp.EMISSIONSDATA_MAP, "TestCaptureData")
    delete!(EMInp.NODE_MAP, "TestSource")
    delete!(EMInp.NODE_MAP, "TestNetworkNode")
    delete!(EMInp.NODE_MAP, "TestStorage")
    delete!(EMInp.NODE_MAP, "TestStorageDefault")
    delete!(EMInp.LINK_MAP, "TestLink")
    delete!(EMInp.ELEMENT_MAP, "TestElement")
end
