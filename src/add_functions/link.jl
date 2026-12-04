"""
    create_links(
        𝒩::Vector{<:EMB.Node},
        case_data::AbstractCaseData,
        case_desc::Union{AbstractCaseDesc,AbstractElementDesc},
        modeltype::EnergyModel;
        prefix::String="",
    )

Returns a `Vector{Link}` consisting of all specified links for the node set, a
`Vector{Node}` of the `Node`s with specified links, and the unique `Vector{Resource}` of
the resources coupled to the availability node.

The `prefix` of the node ids is used for matching the node ids of the links through
[`match_node`](@ref).
"""
function create_links(
    𝒩::Vector{<:EMB.Node},
    case_data::AbstractCaseData,
    case_desc::Union{AbstractCaseDesc,AbstractElementDesc},
    modeltype::EnergyModel;
    prefix::String="",
)
    # Instantiate the vectors
    ℒᵈⁱʳ = Link[]
    𝒩ᵈⁱʳ = EMB.Node[]
    𝒫ᵈⁱʳ = Resource[]

    # Create all specified links
    if !isempty(get_links(case_desc))
        for (_, link_data) ∈ get_links(case_desc)
            from = match_node(link_data["from"], 𝒩; prefix)
            to = match_node(link_data["to"], 𝒩; prefix)
            push!(
                ℒᵈⁱʳ,
                create_single_link(
                    map_type(LINK_MAP, link_data, "type"),
                    from,
                    to,
                    link_data,
                    case_data,
                    storyline(case_data),
                    modeltype,
                ),
            )
            append!(𝒩ᵈⁱʳ, [from, to])
            isa(from, Availability) && append!(𝒫ᵈⁱʳ, inputs(to))
            isa(to, Availability) && append!(𝒫ᵈⁱʳ, outputs(from))
        end
    end
    return ℒᵈⁱʳ, unique(𝒩ᵈⁱʳ), unique(𝒫ᵈⁱʳ)
end

"""
    create_single_link(from::EMB.Node, to::EMB.Node)
    create_single_link(
        link_type::Type{<:Link},
        from::EMB.Node,
        to::EMB.Node,
        link_data::Dict,
        case_data::AbstractCaseData,
        storyline::AbstractStoryline,
        modeltype::EnergyModel,
    )

Returns a `Link` between two nodes. Depending on the chosen input, it either creates a
[`Direct`](@extref EnergyModelsBase.Direct) for the connections to the `Availability` node,
or the specified `link_type`.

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
    formulation = map_type(LINK_MAP, link_data, "formulation")
    return link_type(string(from.id, "-", to.id), from, to, formulation())
end
