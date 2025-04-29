function INP.create_single_node(
    nodetype::Type{CO2Source},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the node
    tmp = CO2Source(
        i,
        time_profile(node["capacity"], 𝒯),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node["output"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function INP.create_single_node(
    nodetype::Type{CO2Storage},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the node
    tmp = CO2Storage(
        i,
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node["charge_parameters_type"]],
            node,
            "charge",
            𝒯,
            storyline,
        ),
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            node,
            "level",
            𝒯,
            storyline,
        ),
        match_resource(node["stored_resource"], 𝒫),
        resource_dict(Dict(node["input"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function INP.create_single_node(
    nodetype::Union{Type{RefNetworkNodeRetrofit},Type{CCSRetroFit}},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the node
    tmp = nodetype(
        i,
        time_profile(node["capacity"], 𝒯),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
        match_resource(node["co2_proxy_resource"], 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
