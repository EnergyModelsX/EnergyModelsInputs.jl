
"""
create_single_link(node, nodes)

This function creates appropiate link(s) between the given node and the availability node
base on the type of the given node.
"""
function create_single_link(node, nodes::Array{EMB.Node})
    tmp = [
        Direct(parse(Int64, string(nodes[1].id, node.id)), nodes[1], node, Linear()),
        Direct(parse(Int64, string(node.id, nodes[1].id)), node, nodes[1], Linear()),
    ]

    return tmp
end

function create_single_link(node::RefSource, nodes::Array{EMB.Node})
    tmp = [Direct(parse(Int64, string(node.id, nodes[1].id)), node, nodes[1], Linear())]

    return tmp
end

function create_single_link(node::RefSink, nodes::Array{EMB.Node})
    tmp = [Direct(parse(Int64, string(nodes[1].id, node.id)), nodes[1], node, Linear())]

    return tmp
end
