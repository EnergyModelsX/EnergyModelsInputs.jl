"""
    create_links(
        𝒩::Vector{<:EMB.Node},
        case_data::AbstractCaseData,
        case_desc::AbstractCaseDesc,
        modeltype::EnergyModel,
    )

Returns a `Vector{Link}` consisting of all links for the specified node set. The direct
specification for the links is included in the `case_desc`.
"""
function create_links(
    𝒩::Vector{<:EMB.Node},
    case_data::AbstractCaseData,
    case_desc::AbstractCaseDesc,
    modeltype::EnergyModel,
)
    # Instantiate the vectors
    ℒ = Link[]
    𝒩ᵈⁱʳᵉᶜᵗ = EMB.Node[]

    # Create all specified links
    if !isempty(get_links(case_desc))
        for (_, link_data) ∈ get_links(case_desc)
            from = match_node(link_data["from"], 𝒩)
            to = match_node(link_data["to"], 𝒩)
            push!(
                ℒ,
                create_single_link(
                    LINK_MAP[link_data["type"]],
                    from,
                    to,
                    link_data,
                    case_data,
                    storyline(case_data),
                    modeltype,
                ),
            )
            append!(𝒩ᵈⁱʳᵉᶜᵗ, [from, to])
        end
    end

    # Create the unspecified links with the availability node
    avail = filter(n -> isa(n, Availability), 𝒩)[1]
    remaining_nodes = setdiff(𝒩, unique(vcat(𝒩ᵈⁱʳᵉᶜᵗ, EMB.Node[avail])))
    for n ∈ remaining_nodes
        has_output(n) && push!(ℒ, create_single_link(n, avail))
        has_input(n) && push!(ℒ, create_single_link(avail, n))
    end

    return ℒ
end

"""
    create_single_link(from::EMB.Node, to::EMB.Node, case_desc)
    create_single_link(
        link_type::Type{<:Link},
        from::EMB.Node,
        to::EMB.Node,
        link_data::Dict,
        case_data::AbstractCaseData,
        storyline::AbstractStoryline,
        modeltype::EnergyModel,
    )

Returns a `Vector{<:Link}` for the link between two nodes. Depending on the chosen input,
it either creates a [`Direct`](@extref EnergyModelsBase.Direct) for the connections to the
`Availability` node, or the specified `link_type`.

If the `link_type` is not specified, it returns a simple [`Direct`](@extref EnergyModelsBase.Direct)
link. This case is only relevant for connections to the `Availability` node.
"""
create_single_link(from::EMB.Node, to::EMB.Node) =
    Direct(string(from.id, "-", to.id), from, to, Linear())
function create_single_link(
    link_type::Type{<:Link},
    from::EMB.Node,
    to::EMB.Node,
    link_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    return link_type(
        string(from.id, "-", to.id), from, to, LINK_MAP[link_data["formulation"]](),
    )
end
