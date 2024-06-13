
"""
create_single_link(node, nodes)

This function creates appropiate link(s) between the given node and the availability node
base on the type of the given node.
"""
function create_single_link(
    linktype,
    node1::EMB.Node,
    node2::EMB.Node,
    formulation,
    casetype,
)
    tmp = [linktype(string(node1.id, "-", node2.id), node1, node2, formulation())]

    return tmp
end

function create_single_link(
    linktype,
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
    linktype,
    node::RefSource,
    nodes::Array{EMB.Node},
    formulation,
    casetype,
)
    tmp = [linktype(string(node.id, "-", nodes[1].id), node, nodes[1], formulation())]

    return tmp
end

function create_single_link(
    linktype,
    node::RefSink,
    nodes::Array{EMB.Node},
    formulation,
    casetype,
)
    tmp = [linktype(string(nodes[1].id, "-", node.id), nodes[1], node, formulation())]

    return tmp
end
