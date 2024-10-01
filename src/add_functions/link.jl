
"""
    create_single_link(
        linktype::Type{<:Link},
        node,
        nodes,
        formulation,
        casetype,
    )

This function creates appropiate link(s) between a given `node` and other nodes. Depending
on the type of both `node` and `nodes`, different connections are specified:

- `node::EMB.Node` and `nodes::EMB.Node`:\n
  A single link is created from `node` to `nodes`.
- `node::EMB.Node` and `nodes::Array{EMB.Node}`:\n
  The `node` is coupled with two links with the `Availability` node specified in `nodes`.
- `node::Source` and `nodes::Array{EMB.Node}`:\n
  The `Source` is coupled with the `Availability` node specified in `nodes`.
- `node::Sink` and `nodes::Array{EMB.Node}`:\n
  The `Sink` is coupled with the `Availability` node specified in `nodes`.
"""
function create_single_link(
    linktype::Type{<:Link},
    node::EMB.Node,
    nodes::EMB.Node,
    formulation,
    casetype,
)
    tmp = [linktype(string(node.id, "-", nodes.id), node, nodes, formulation())]

    return tmp
end

function create_single_link(
    linktype::Type{<:Link},
    node::EMB.Node,
    nodes::Array{EMB.Node},
    formulation,
    casetype,
)
    tmp = [
        linktype(string(nodes[1].id, "-", node.id), nodes[1], node, formulation()),
        linktype(string(node.id, "-", nodes[1].id), node, nodes[1], formulation()),
    ]

    return tmp
end

function create_single_link(
    linktype::Type{<:Link},
    node::Source,
    nodes::Array{EMB.Node},
    formulation,
    casetype,
)
    tmp = [linktype(string(node.id, "-", nodes[1].id), node, nodes[1], formulation())]

    return tmp
end

function create_single_link(
    linktype::Type{<:Link},
    node::Sink,
    nodes::Array{EMB.Node},
    formulation,
    casetype,
)
    tmp = [linktype(string(nodes[1].id, "-", node.id), nodes[1], node, formulation())]

    return tmp
end
