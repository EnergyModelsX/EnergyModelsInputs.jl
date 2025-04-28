function INP.create_single_node(
    nodetype::Type{HeatPump},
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
        node["minimum_load"],
        time_profile(node["temperature_source"], 𝒯),
        time_profile(node["temperature_sink"], 𝒯),
        time_profile(node["carnot_efficiency"], 𝒯),
        resource_match(node["heat_resource"], 𝒫),
        resource_match(node["driving_force_resource"], 𝒫),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node["output"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
function INP.create_single_node(
    nodetype::Type{ThermalEnergyStorage},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    # Extract the resources
    𝒫 = INP.products(casedata)

    # Create the node
    tmp = ThermalEnergyStorage{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        INP.get_charge_parameters(
            INP.STORAGEPARAMETERS_MAP[node["charge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        INP.get_level_parameters(
            INP.STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        resource_match(node["stored_resource"], 𝒫),
        node["heat_loss_factor"],
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )
    return tmp
end
