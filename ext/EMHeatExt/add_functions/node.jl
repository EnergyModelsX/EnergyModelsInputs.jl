function INP.create_single_node(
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

    # Create the node
    tmp = node_type(
        id,
        time_profile(node_data["capacity"], 𝒯),
        node_data["minimum_load"],
        time_profile(node_data["temperature_source"], 𝒯),
        time_profile(node_data["temperature_sink"], 𝒯),
        time_profile(node_data["carnot_efficiency"], 𝒯),
        match_resource(node_data["heat_resource"], 𝒫),
        match_resource(node_data["driving_force_resource"], 𝒫),
        time_profile(node_data["OPEX_variable"], 𝒯),
        time_profile(node_data["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node_data["output"]), 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
    )

    return tmp
end
function INP.create_single_node(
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

    # Create the node
    tmp = ThermalEnergyStorage{INP.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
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
        node_data["heat_loss_factor"],
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
    )
    return tmp
end
