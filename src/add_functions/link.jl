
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
