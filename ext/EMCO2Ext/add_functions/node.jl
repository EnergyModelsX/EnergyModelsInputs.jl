function INP.create_single_node(
    node_type::Type{CO2Source},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)

    # Create the node
    return CO2Source(
        id,
        time_profile(node_data["capacity"], 𝒯),
        time_profile(node_data["OPEX_variable"], 𝒯),
        time_profile(node_data["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node_data["output"]), 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
    )
end

function INP.create_single_node(
    node_type::Type{CO2Storage},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)

    # Create the node
    return CO2Storage(
        id,
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node_data["charge_parameters_type"]],
            "charge",
            node_data,
            𝒯,
            storyline,
        ),
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node_data["level_parameters_type"]],
            "level",
            node_data,
            𝒯,
            storyline,
        ),
        match_resource(node_data["stored_resource"], 𝒫),
        resource_dict(Dict(node_data["input"]), 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
    )
end

function INP.create_single_node(
    node_type::Union{Type{RefNetworkNodeRetrofit},Type{CCSRetroFit}},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)

    # Create the node
    return node_type(
        id,
        time_profile(node_data["capacity"], 𝒯),
        time_profile(node_data["OPEX_variable"], 𝒯),
        time_profile(node_data["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        match_resource(node_data["co2_proxy_resource"], 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
    )
end
