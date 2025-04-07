function INP.create_single_node(
    nodetype::Union{Type{SimpleElectrolyzer}, Type{Electrolyzer}},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = INP.time_structure(casedata)
    𝒫 = INP.products(casedata)

    # Create the node
    tmp = nodetype(
        i,
        time_profile(node["capacity"], 𝒯),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
        get_load_limits(node, storyline, LOAD_MAP[node["load_limits_type"]], 𝒯),
        node["degradation_rate"],
        time_profile(node["stack_replacement_cost"], 𝒯),
        node["stack_lifetime"],
    )

    return tmp
end

function get_load_limits(
    node,
    storyline::AbstractStoryline,
    _::Type{LoadLimits},
    𝒯::TimeStructure
)

    return LoadLimits(
        node["minimum_load"],
        node["maximum_load"],
    )
end
