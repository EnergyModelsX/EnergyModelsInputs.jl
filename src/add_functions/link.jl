"""
    create_links(𝒩::Vector{<:EMB.Node}, casedesc, casedata, modeltype)

This function creates links between all the given nodes in 𝒩 and the availability node.
"""
function create_links(𝒩::Vector{<:EMB.Node}, casedesc, casedata, modeltype)
    ℒ = Link[]
    𝒩ᵈⁱʳᵉᶜᵗ = EMB.Node[]

    if !isempty(get_links(casedesc))
        for (_, link) ∈ get_links(casedesc)
            from = match_node(link["from"], 𝒩)
            to = match_node(link["to"], 𝒩)
            append!(
                ℒ,
                create_single_link(
                    from,
                    to,
                    LINK_MAP[link["type"]],
                    casedata,
                    link,
                    LINK_MAP[link["formulation"]],
                    modeltype,
                    case(casedata),
                ),
            )
            append!(𝒩ᵈⁱʳᵉᶜᵗ, [from, to])
        end
    end

    avail = filter(n -> isa(n, Availability), 𝒩)[1]
    remaining_nodes = setdiff(𝒩, unique(vcat(𝒩ᵈⁱʳᵉᶜᵗ, EMB.Node[avail])))
    for node ∈ remaining_nodes
        append!(ℒ, create_single_link(node, avail, case(casedata)))
        append!(ℒ, create_single_link(avail, node, case(casedata)))
    end

    return ℒ
end

"""
    create_single_link(from::EMB.Node, to::EMB.Node, casetype)
    create_single_link(from::EMB.Node, to::Source, casetype)
    create_single_link(from::Sink, to::EMB.Node, casetype)

    create_single_link(from::EMB.Node, to::EMB.Node, linktype::Type{<:Link}, casedata, link, formulation, modeltype, casetype)

Returns an `Vector{<:Link}` for the link between two nodes. Depending on the chosen input,
it either creates a [`Direct`](@extref EnergyModelsBase.Direct) for the connections to the
`Availability` node, or the specified linktype.

If the `linktype` is not specified, it returns a simple [`Direct`](@extref EnergyModelsBase.Direct)
link. This case is only relevant for connections to the `Availability` node.
"""
create_single_link(from::EMB.Node, to::EMB.Node, casetype) =
    [Direct(string(from.id, "-", to.id), from, to, Linear())]
create_single_link(from::EMB.Node, to::Source, casetype) = Link[]
create_single_link(from::Sink, to::EMB.Node, casetype) = Link[]

function create_single_link(
    from::EMB.Node,
    to::EMB.Node,
    linktype::Type{<:Link},
    casedata,
    link,
    formulation,
    modeltype,
    casetype,
)
    return [linktype(string(from.id, "-", to.id), from, to, formulation())]
end
