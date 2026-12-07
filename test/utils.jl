using Logging

"""
    fetch_element(elements, id)

Fetch the element with the given `id` from the `elements` array.
"""
function fetch_element(elements, id)
    for element ∈ elements
        if element.id == id
            return element
        end
    end
end

function test_create_input_files(
    case::Case,
    modeltype::EnergyModel,
    datafolder::String,
    casename::String,
    type_of_case::Type{<:AbstractCase},
    m::Model,
    𝒯::TimeStructure;
    default_map::OrderedDict=OrderedDict(),
    default_to_tech::OrderedDict=OrderedDict(),
    default_regions::Vector{EMG.Area}=Vector{EMG.Area}(),
    remove_generated_files::Bool=true,
    optimizer=optimizer,
    objective_addition::Real=0.0, # Hack to add missing contribution from disconnected nodes
    create_default_elements_from_techs::Bool=true,
)
    # Get the global logger and set the loglevel to Error
    logger_org = global_logger()
    logger_new = ConsoleLogger(Error)
    global_logger(logger_new)

    # Extract the nodes and links
    𝒩 = get_nodes(case)
    ℒ = get_links(case)

    type_of_model = typeof(modeltype)

    # Create two temporary directories for modified initial input files and the generated
    # files
    tmp_generated = joinpath(pkgdir(EnergyModelsInputs), "test", "data", " $(casename)_gen")
    if !isdir(tmp_generated)
        mkdir(tmp_generated)
    end
    tmp_copy = mktempdir(datafolder; prefix="copy_files_", cleanup=true)
    cp(
        joinpath(datafolder, "Default"),
        joinpath(tmp_copy, "Default");
        force=true,
    )

    # Modify the copied case file
    techs = YAML.load_file(joinpath(tmp_copy, "Default", "techs.yml"))
    #links = Dict(:direct_link => techs["direct_link"])
    delete!(techs, "direct_link")
    dummy_res = ResourceCarrier("", 0)
    dummy_node = GenAvailability("", [dummy_res])
    ℒᵈ = [Direct("direct_link", dummy_node, dummy_node, Linear())]
    default_elements::Vector{AbstractElement} = ℒᵈ
    if !isempty(techs) && create_default_elements_from_techs
        YAML.write_file(
            joinpath(tmp_copy, "Default", "case_temp.yml"),
            Dict("techs" => techs),
        )

        _, case_default_techs, modeltype =
            setup_case_model(tmp_copy, type_of_model, 𝒯, BaseCase("case_temp"))
        𝒩ᵈ = get_nodes(case_default_techs)
        append!(default_elements, 𝒩ᵈ)
    end

    elements = vcat(𝒩, ℒ)
    if isa(EMInp.parse_case(case), EMInp.SystemGeo)
        # If the case is a SystemGeo, we also need to add areas and transmissions
        areas = get_areas(case)
        transmission_modes = modes(get_transmissions(case))
        default_elements = vcat(default_elements, default_regions)
        elements = vcat(elements, areas, transmission_modes)
    end
    merge!(default_map,
        OrderedDict(
            Dict(
                "element" => fetch_element(default_elements, dict[:id]),
                "anchor" => dict[:anchor],
                "id" => key,
            ) => [
                fetch_element(elements, val) for
                val ∈ dict[:ids] if !isnothing(fetch_element(elements, val))
            ] for (key, dict) ∈ default_to_tech if
            !isnothing(fetch_element(default_elements, dict[:id]))
        ),
    )

    # Create the input files and read the model from the input files
    create_input_files(
        case,
        modeltype,
        tmp_generated;
        default_map,
        casename,
        profile_threshold=3,
    )
    m_input, case_input, modeltype_input =
        setup_case_model(tmp_generated, type_of_model, 𝒯, type_of_case(casename))

    # Run and solve the model
    set_optimizer(m_input, optimizer)
    optimize!(m_input)

    # Remove the temporary directory
    if remove_generated_files
        rm(tmp_generated; recursive=true)
    end

    # Reset the loglevel
    global_logger(logger_org)

    @testset "Input files creation" begin
        # Test that the results are exactily the same
        @test objective_value(m) + objective_addition ≈ objective_value(m_input)
    end
end

function get_defaults(case)
    ng = filter(p -> p.id == "ng", get_products(case))[1]
    power = filter(p -> p.id == "power", get_products(case))[1]
    transmissions = get_transmissions(case)
    transmission_modes = modes(transmissions)
    default_ng_pipeline = PipeSimple(
        "ng_pipe_35",
        ng,
        ng,
        power,
        FixedProfile(0.01),
        FixedProfile(35),
        FixedProfile(0.01),
        FixedProfile(0),
        FixedProfile(2),
    )
    default_power_line = RefStatic(
        "power_line_50",
        power,
        FixedProfile(50),
        FixedProfile(0.06557081),
        FixedProfile(0),
        FixedProfile(2),
        2,
    )
    default_lng_ship = RefDynamic(
        "lng_ship_100",
        ng,
        FixedProfile(100),
        FixedProfile(0.05),
        FixedProfile(0),
        FixedProfile(2),
        1,
    )
    default_map = OrderedDict(
        Dict(
            "element" => default_ng_pipeline,
            "anchor" => "default_ng_pipeline",
            "id" => "default_ng_pipeline",
        ) => [
            fetch_element(transmission_modes, val) for
            val ∈ ["Oslo_Trondheim-ng_pipe_35", "Oslo_Trondheim-ng_pipe_linepack"]
        ],
        Dict(
            "element" => default_power_line,
            "anchor" => "default_power_line",
            "id" => "default_power_line",
        ) => [
            fetch_element(transmission_modes, val) for val ∈
            ["Bergen_Trondheim-power_line_50", "Oslo_Bergen-powerline_osl_bgo"]
        ],
        Dict(
            "element" => default_lng_ship,
            "anchor" => "default_lng_ship",
            "id" => "default_lng_ship",
        ) => [
            fetch_element(transmission_modes, val) for
            val ∈ ["Oslo_Bergen-lng_ship_100", "Bergen_Trondheim-lng_ship_100"]
        ],
    )

    areas = get_areas(case)
    default_regions = areas[2:3]
    return default_map, default_regions
end

# Test types for the interface used by extensions of other packages
struct TestResource <: Resource
    id::Any
    co2_int::Float64
    temperature::Float64
end
struct TestCaptureData <: CaptureData{Float64}
    co2_capture::Float64
end
struct TestSource <: Source
    id::Any
    cap::TimeProfile
    opex_var::TimeProfile
    opex_fixed::TimeProfile
    output::Dict{<:Resource,<:Real}
    data::Vector{<:ExtensionData}
end
struct TestNetworkNode <: NetworkNode
    id::Any
    cap::TimeProfile
    opex_var::TimeProfile
    opex_fixed::TimeProfile
    input::Dict{<:Resource,<:Real}
    output::Dict{<:Resource,<:Real}
    loss_factor::Float64
    data::Vector{<:ExtensionData}
end
struct TestStorage{T} <: Storage{T}
    id::Any
    charge::EMB.AbstractStorageParameters
    level::EMB.UnionCapacity
    discharge::EMB.AbstractStorageParameters
    stor_res::Resource
    input::Dict{<:Resource,<:Real}
    output::Dict{<:Resource,<:Real}
    level_init::Float64
    data::Vector{<:ExtensionData}
end
struct TestStorageDefault{T} <: Storage{T}
    id::Any
    charge::EMB.AbstractStorageParameters
    level::EMB.UnionCapacity
    stor_res::Resource
    input::Dict{<:Resource,<:Real}
    output::Dict{<:Resource,<:Real}
    data::Vector{<:ExtensionData}
end
struct TestLink <: Link
    id::Any
    from::EMB.Node
    to::EMB.Node
    formulation::EMB.Formulation
    loss::Float64
end
abstract type TestElement <: AbstractElement end
struct TestElementA <: TestElement
    id::Any
end
