function EMInp.create_single_node(
    node_type::Type{HeatPump},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the node
    tmp = node_type(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        node_data["minimum_load"],
        time_profile(node_data["temperature_source"], 𝒯, dir_data),
        time_profile(node_data["temperature_sink"], 𝒯, dir_data),
        time_profile(node_data["carnot_efficiency"], 𝒯, dir_data),
        match_resource(node_data["resource_heat"], 𝒫),
        match_resource(node_data["resource_driving_force"], 𝒫),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )

    return tmp
end
function EMInp.create_single_node(
    node_type::Type{ThermalEnergyStorage},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the node
    tmp = ThermalEnergyStorage{EMInp.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
        id,
        get_stor_params(
            EMInp.STORAGEPARAMETERS_MAP[node_data["charge_parameters_type"]],
            "charge",
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        get_stor_params(
            EMInp.STORAGEPARAMETERS_MAP[node_data["level_parameters_type"]],
            "level",
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        match_resource(node_data["resource_stored"], 𝒫),
        node_data["heat_loss_factor"],
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
    return tmp
end
