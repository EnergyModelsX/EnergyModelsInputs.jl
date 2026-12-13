# Element and element description types used for testing the extensibility
struct DummyElement <: EMB.AbstractElement
    id::String
end
struct DummyDesc <: EMInp.AbstractElementDesc
    ids::Vector{String}
end
struct MissingDesc <: EMInp.AbstractElementDesc end
struct DuplicateDesc <: EMInp.AbstractElementDesc end

EMInp.create_element_desc(
    desc_type::Type{DummyDesc},
    data::Dict,
    casetype::EMInp.AbstractInputCase,
    storyline::EMInp.AbstractStoryline,
) = DummyDesc(data["dummies"])
EMInp.requires(::Type{DummyDesc}) = (EMB.Node,)
EMInp.requires(::Type{MissingDesc}) = (DummyElement,)
function EMInp.create_elements(
    desc::DummyDesc,
    𝒳ᵛᵉᶜ::Vector{Vector},
    casedata::EMInp.AbstractCaseData,
    modeltype::EnergyModel,
)
    𝒩 = get_nodes(𝒳ᵛᵉᶜ)
    𝒟 = DummyElement[DummyElement("$(id)_$(length(𝒩))") for id ∈ desc.ids]
    return Vector[𝒟], Vector{Function}[]
end
function EMInp.create_elements(
    ::DuplicateDesc,
    ::Vector{Vector},
    ::EMInp.AbstractCaseData,
    ::EnergyModel,
)
    return Vector[EMB.Node[]], Vector{Function}[]
end

# Create the case data of the base case
𝒯 = TwoLevel(4, 1, SimpleTimes(24, 1))
casedata, _ = EMInp.create_casedata(
    datafolder,
    OperationalModel,
    𝒯,
    BaseStoryline(),
    BaseCase("case_base"),
)
modeltype = EMInp.get_modeltype(casedata)
techs = get_nodes(EMInp.case_desc(casedata))
links = get_links(EMInp.case_desc(casedata))

# Function for creating case data with a new case description
function casedata_elem(descs...)
    desc = EMInp.ElementCaseDesc(collect(descs))
    return EMInp.CaseData(casedata, desc)
end
nodelink_desc() = EMInp.NodeLinkDesc(deepcopy(techs), deepcopy(links))

@testset "Case description creation" begin
    desc_types(desc) = typeof.(EMInp.get_element_desc(desc))

    # Test the keys of the element descriptions
    @test EMInp.element_names(BaseCase("case")) == ["links", "techs"]
    @test EMInp.element_names(GeoBaseCase("case")) == ["areas", "transmissions"]

    # Test the case descriptions of the base case
    @test desc_types(EMInp.case_desc(casedata)) == [EMInp.NodeLinkDesc]
    data = Dict("techs" => Dict(), "links" => Dict())
    desc = EMInp.create_casedesc(data, BaseCase("case"), BaseStoryline())
    @test desc_types(desc) == [EMInp.NodeLinkDesc]

    # Test the case descriptions of the geography case
    data = Dict("techs" => Dict(), "areas" => Dict(), "transmissions" => Dict())
    desc = EMInp.create_casedesc(data, GeoBaseCase("case"), BaseStoryline())
    @test desc_types(desc) == [EMGExt.AreaTransDesc]
end

@testset "Element supertypes" begin
    # Test the registered element supertypes of nodes and links
    # - EMInp.element_type_map(::Type{<:EMB.Node})
    # - EMInp.element_type_map(::Type{<:Link})
    # - EMInp.element_accessor(::Type{<:EMB.Node})
    # - EMInp.element_accessor(::Type{<:Link})
    @test EMInp.ELEMENT_MAP["Node"] == EMB.Node
    @test EMInp.ELEMENT_MAP["Link"] == EMB.Link
    @test EMInp.element_type_map(EMB.Node) == EMInp.NODE_MAP
    @test EMInp.element_type_map(EMB.Link) == EMInp.LINK_MAP
    @test EMInp.element_accessor(EMB.Node) == get_nodes
    @test EMInp.element_accessor(EMB.Link) == get_links

    # Test that areas are registered as elements, but not transmission modes
    # - EMInp.element_type_map(::Type{<:Area})
    # - EMInp.element_accessor(::Type{<:Area})
    @test EMInp.ELEMENT_MAP["Area"] == Area
    @test !haskey(EMInp.ELEMENT_MAP, "TransmissionMode")
    @test EMInp.element_type_map(Area) == EMGExt.AREA_MAP
    @test EMInp.element_accessor(Area) == get_areas
end

@testset "Node and link description" begin
    # Test the accessor functions
    desc = EMInp.case_desc(casedata_elem(nodelink_desc()))
    @test isa(EMInp.get_element_desc(desc, EMInp.NodeLinkDesc), EMInp.NodeLinkDesc)
    @test isnothing(EMInp.get_element_desc(desc, DummyDesc))
    @test get_nodes(desc) == techs
    @test get_links(desc) == links
    @test get_nodes(EMInp.ElementCaseDesc(EMInp.AbstractElementDesc[])) == Dict()
end

@testset "Area and transmission description" begin
    # Create the case data of the geography case
    casedata_geo, _ = EMInp.create_casedata(
        datafolder,
        OperationalModel,
        𝒯,
        BaseStoryline(),
        GeoBaseCase("case_geo"),
    )
    desc_geo = EMInp.case_desc(casedata_geo)
    areas() = deepcopy(get_areas(desc_geo))
    transmissions() = deepcopy(get_transmissions(desc_geo))
    areatrans_desc(data) = EMInp.create_element_desc(
        EMGExt.AreaTransDesc,
        data,
        GeoBaseCase("case_geo"),
        BaseStoryline(),
    )
    casedata_geo_elem(desc) = EMInp.CaseData(casedata_geo, EMInp.ElementCaseDesc([desc]))

    # Create the case with areas and transmission corridors
    desc = areatrans_desc(Dict("areas" => areas(), "transmissions" => transmissions()))
    @test get_areas(desc) == get_areas(desc_geo)
    @test get_transmissions(desc) == get_transmissions(desc_geo)
    case = EMInp.create_case(casedata_geo_elem(desc), modeltype)
    𝒜 = get_areas(case)
    @test isa(get_elements_vec(case)[3], Vector{<:EMG.Area})
    @test isa(get_elements_vec(case)[4], Vector{<:EMG.Transmission})
    @test all(isa(EMG.availability_node(a), GeoAvailability) for a ∈ 𝒜)
    @test get_couplings(case) == [[get_nodes, get_links], [get_areas, get_transmissions]]

    # Test that all elements are written
    dir_write = mktempdir()
    @test_logs min_level=Base.CoreLogging.Warn create_input_files(case, modeltype, dir_write)
    rm(dir_write; recursive=true)

    # Test that a missing key of areas or transmission corridors results in an error
    @test_throws ArgumentError areatrans_desc(Dict("areas" => areas()))
    @test_throws ArgumentError areatrans_desc(Dict("transmissions" => transmissions()))
end

@testset "Extensibility" begin
    # Test that a new element description is created after its requirements
    casedata_dummy = casedata_elem(DummyDesc(["a", "b"]), nodelink_desc())
    case = EMInp.create_case(casedata_dummy, modeltype)
    𝒩 = get_nodes(case)
    𝒟 = filter(el -> isa(el, Vector{DummyElement}), get_elements_vec(case))
    @test length(𝒟) == 1
    @test [d.id for d ∈ 𝒟[1]] == ["a_$(length(𝒩))", "b_$(length(𝒩))"]
    @test get_couplings(case) == [[get_nodes, get_links]]

    # Test that a registered element description is read from the case data
    data = Dict("techs" => deepcopy(techs), "links" => deepcopy(links), "dummies" => ["c"])
    EMInp.ELEMENTDESC_MAP["dummies"] = DummyDesc
    desc = try
        EMInp.create_casedesc(data, BaseCase("case"), BaseStoryline())
    finally
        delete!(EMInp.ELEMENTDESC_MAP, "dummies")
    end
    case = EMInp.create_case(EMInp.CaseData(casedata, desc), modeltype)
    𝒟 = filter(el -> isa(el, Vector{DummyElement}), get_elements_vec(case))
    @test [d.id for d ∈ 𝒟[1]] == ["c_$(length(get_nodes(case)))"]

    # Test that elements that are not written result in a warning
    dir_write = mktempdir()
    @test_logs (:warn, r"`DummyElement`") match_mode=:any create_input_files(
        case,
        modeltype,
        dir_write,
    )
    rm(dir_write; recursive=true)

    # Test that unmet requirements and duplicate element types result in errors
    @test_throws ErrorException EMInp.create_case(casedata_elem(MissingDesc()), modeltype)
    @test_throws ErrorException EMInp.create_case(
        casedata_elem(nodelink_desc(), DuplicateDesc()),
        modeltype,
    )
end
