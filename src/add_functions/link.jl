
"""
    create_single_link(
        linktype::Type{<:Link},
        from,
        to,
        formulation,
        casetype,
    )

This function creates appropiate link(s) between a given `node` and other nodes. Depending
on the type of both `node` and `nodes`, different connections are specified:

"""
function create_single_link(
    linktype::Type{<:Link},
    from::EMB.Node,
    to::EMB.Node,
    formulation,
    casetype,
)
    tmp = [linktype(string(from.id, "-", to.id), from, to, formulation())]

    return tmp
end

function create_single_link(
    linktype::Type{<:Link},
    from::EMB.Node,
    to::Source,
    formulation,
    casetype,
)
    return Link[]
end

function create_single_link(
    linktype::Type{<:Link},
    from::Sink,
    to::EMB.Node,
    formulation,
    casetype,
)
    return Link[]
end
