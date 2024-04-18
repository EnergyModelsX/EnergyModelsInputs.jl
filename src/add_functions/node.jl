
"""
    create_single_node(
        nodetype,
        modeltype::EnergyModel,
        node, T::TimeStructure,
        𝒫,
        i,
        storyline::AbstractStoryline,
        case
    )

Creates a single node of the given type with the data provided in node. The function can
be redispatched for specific storylines or cases.
"""
function create_single_node(
    nodetype::Type{RefSource},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    𝒫,
    i,
    storyline::AbstractStoryline,
    case,
)
    tmp = RefSource(
        i,
        time_profile(node["Capacity"], T),
        time_profile(node["Opex_var"], T),
        time_profile(node["Opex_fixed"], T),
        resource_dict(Dict(node["Output"]), 𝒫),
        create_extra_data(node, nodetype, modeltype, T, 𝒫),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefNetworkNode},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    𝒫,
    i,
    storyline::AbstractStoryline,
    case,
)
    tmp = RefNetworkNode(
        i,
        time_profile(node["Capacity"], T),
        time_profile(node["Opex_var"], T),
        time_profile(node["Opex_fixed"], T),
        resource_dict(Dict(node["Input"]), 𝒫),
        resource_dict(Dict(node["Output"]), 𝒫),
        create_extra_data(node, nodetype, modeltype, T, 𝒫),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefStorage},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    𝒫,
    i,
    storyline::AbstractStoryline,
    case,
)
    tmp = RefStorage(
        i,
        time_profile(node["Rate_cap"], T),
        time_profile(node["Stor_cap"], T),
        time_profile(node["Opex_var"], T),
        time_profile(node["Opex_fixed"], T),
        resource_match(node["Stor_res"], 𝒫),
        resource_dict(Dict(node["Input"]), 𝒫),
        resource_dict(Dict(node["Output"]), 𝒫),
        create_extra_data(node, nodetype, modeltype, T, 𝒫),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefSink},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    𝒫,
    i,
    storyline,
    case,
)
    tmp = RefSink(
        i,
        time_profile(node["Capacity"], T),
        Dict(Symbol(k) => time_profile(v, T) for (k, v) ∈ node["Penalty"]),
        resource_dict(Dict(node["Input"]), 𝒫),
        create_extra_data(node, nodetype, modeltype, T, 𝒫),
    )

    return tmp
end
