
"""
    create_single_node(
        nodetype,
        modeltype::EnergyModel,
        node,
        i,
        storyline::AbstractStoryline,
        case
    )

Creates a single node of the given type with the data provided in node. The function can
be redispatched for specific storylines or cases.
"""
function create_single_node(
    nodetype::Type{RefSource},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = RefSource(
        i,
        time_profile(node["capacity"], time_structure(casedata)),
        time_profile(node["OPEX_variable"], time_structure(casedata)),
        time_profile(node["OPEX_fixed"], time_structure(casedata)),
        resource_dict(Dict(node["output"]), products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefNetworkNode},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = RefNetworkNode(
        i,
        time_profile(node["capacity"], time_structure(casedata)),
        time_profile(node["OPEX_variable"], time_structure(casedata)),
        time_profile(node["OPEX_fixed"], time_structure(casedata)),
        resource_dict(Dict(node["input"]), products(casedata)),
        resource_dict(Dict(node["output"]), products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefStorage},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = RefStorage(
        i,
        time_profile(node["Rate_cap"], time_structure(casedata)),
        time_profile(node["Stor_cap"], time_structure(casedata)),
        time_profile(node["OPEX_variable"], time_structure(casedata)),
        time_profile(node["OPEX_fixed"], time_structure(casedata)),
        resource_match(node["Stor_res"], products(casedata)),
        resource_dict(Dict(node["input"]), products(casedata)),
        resource_dict(Dict(node["output"]), products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefSink},
    casedata,
    node,
    i,
    storyline,
    modeltype::EnergyModel,
    casetype,
)
    map = Dict("penalty_surplus" => :surplus, "penalty_deficit" => :deficit)
    tmp = RefSink(
        i,
        time_profile(node["capacity"], time_structure(casedata)),
        Dict(
            :surplus => time_profile(node["penalty_surplus"], time_structure(casedata)),
            :deficit => time_profile(node["penalty_deficit"], time_structure(casedata)),
        ),
        resource_dict(Dict(node["input"]), products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
