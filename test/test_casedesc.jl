# Element and element description types used for testing the extensibility
struct DummyElement <: EMB.AbstractElement
    id::String
end
struct DummyDesc <: EMInp.AbstractElementDesc
    ids::Vector{String}
end
struct MissingDesc <: EMInp.AbstractElementDesc end
struct DuplicateDesc <: EMInp.AbstractElementDesc end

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
casedata, dir_dest = EMInp.create_casedata(
    datafolder,
    OperationalModel,
    𝒯,
    BaseStoryline(),
    BaseCase("case_base"),
)
rm(dir_dest; recursive=true)
modeltype = EMInp.get_modeltype(casedata)
techs = get_nodes(EMInp.case_desc(casedata))
links = get_links(EMInp.case_desc(casedata))

# Function for creating case data with a new case description
function casedata_elem(descs...)
    desc = EMInp.ElementCaseDesc(collect(descs))
    return EMInp.CaseData(casedata, desc)
end
nodelink_desc() = EMInp.NodeLinkDesc(deepcopy(techs), deepcopy(links))
ids(𝒳) = sort([x.id for x ∈ 𝒳])

@testset "Node and link description" begin
    # Create the case with the legacy and the new case description
    desc_legacy = EMInp.CaseDesc(deepcopy(techs), deepcopy(links))
    case_legacy = EMInp.create_case(EMInp.CaseData(casedata, desc_legacy), modeltype)
    case = EMInp.create_case(casedata_elem(nodelink_desc()), modeltype)

    # Test that the cases are equivalent
    @test ids(get_nodes(case)) == ids(get_nodes(case_legacy))
    @test ids(get_links(case)) == ids(get_links(case_legacy))
    @test get_couplings(case) == [[get_nodes, get_links]]

    # Test that the objective values are equivalent
    m_legacy = run_model(case_legacy, modeltype, optimizer)
    m = run_model(case, modeltype, optimizer)
    @test objective_value(m) ≈ objective_value(m_legacy)

    # Test the accessor functions
    desc = EMInp.case_desc(casedata_elem(nodelink_desc()))
    @test isa(EMInp.get_element_desc(desc, EMInp.NodeLinkDesc), EMInp.NodeLinkDesc)
    @test isnothing(EMInp.get_element_desc(desc, DummyDesc))
    @test get_nodes(desc) == techs
    @test get_links(desc) == links
    @test get_nodes(EMInp.ElementCaseDesc(EMInp.AbstractElementDesc[])) == Dict()
end

@testset "Future value description" begin
    # Create the case data of the receding horizon case
    EMRHExt = Base.get_extension(EMInp, :EMRHExt)
    data_EMRH = joinpath(pkgdir(EMInp), "test", "data", "EMRH")
    𝒯ʳʰ = TwoLevel(1, 1, SimpleTimes(24, 1); op_per_strat=24)
    casedata_rh, dir_rh = EMInp.create_casedata(
        data_EMRH,
        RecHorOperationalModel,
        𝒯ʳʰ,
        BaseStoryline(),
        BaseCase("case_base"),
    )
    rm(dir_rh; recursive=true)
    desc_rh = EMInp.case_desc(casedata_rh)

    # Create the case with the future values first to test the requirements
    descs = [
        EMRHExt.FutureValueDesc(get_future_value(desc_rh)),
        EMInp.NodeLinkDesc(get_nodes(desc_rh), get_links(desc_rh)),
    ]
    casedata_fv = EMInp.CaseData(casedata_rh, EMInp.ElementCaseDesc(descs))
    case = EMInp.create_case(casedata_fv, EMInp.get_modeltype(casedata_rh))

    # Test the elements and the couplings
    𝒳_𝒳 = get_couplings(case)
    @test isa(get_elements_vec(case)[3], Vector{<:EMRH.FutureValue})
    @test length(get_future_value(case)) == length(get_future_value(desc_rh))
    @test [get_nodes, get_links] ∈ 𝒳_𝒳
    @test [get_future_value, get_nodes] ∈ 𝒳_𝒳
    @test [get_future_value] ∈ 𝒳_𝒳
    @test length(𝒳_𝒳) == 3
end

@testset "Area and transmission description" begin
    # Create the case data of the geography case
    casedata_geo, dir_geo = EMInp.create_casedata(
        datafolder,
        OperationalModel,
        𝒯,
        BaseStoryline(),
        GeoBaseCase("case_geo"),
    )
    rm(dir_geo; recursive=true)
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

    # Test that unmet requirements and duplicate element types result in errors
    @test_throws ErrorException EMInp.create_case(casedata_elem(MissingDesc()), modeltype)
    @test_throws ErrorException EMInp.create_case(
        casedata_elem(nodelink_desc(), DuplicateDesc()),
        modeltype,
    )
end
