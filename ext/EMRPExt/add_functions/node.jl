function INP.create_single_node(
    nodetype::Type{NonDisRES},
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
    tmp = NonDisRES(
        i,
        time_profile(node["capacity"], 𝒯),
        time_profile(node["profile"], 𝒯),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node["output"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
function INP.create_single_node(
    nodetype::Type{HydroStor},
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
    tmp = HydroStor{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            node,
            "level",
            𝒯,
            storyline,
        ),
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            node,
            "discharge",
            𝒯,
            storyline,
        ),
        time_profile(node["level_initial"], 𝒯),
        time_profile(node["level_inflow"], 𝒯),
        time_profile(node["level_min"], 𝒯),
        match_resource(node["stored_resource"], 𝒫),
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
function INP.create_single_node(
    nodetype::Type{PumpedHydroStor},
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
    tmp = PumpedHydroStor{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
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
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            node,
            "discharge",
            𝒯,
            storyline,
        ),
        time_profile(node["level_initial"], 𝒯),
        time_profile(node["level_inflow"], 𝒯),
        time_profile(node["level_min"], 𝒯),
        match_resource(node["stored_resource"], 𝒫),
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
function INP.create_single_node(
    nodetype::Type{HydroReservoir},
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
    tmp = HydroReservoir{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            node,
            "level",
            𝒯,
            storyline,
        ),
        time_profile(node["level_inflow"], 𝒯),
        match_resource(node["stored_resource"], 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )
    return tmp
end
function INP.create_single_node(
    nodetype::Type{HydroGate},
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
    tmp = HydroGate(
        i,
        time_profile(node["capacity"], 𝒯),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        match_resource(node["water_resource"], 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )
    return tmp
end
function INP.create_single_node(
    nodetype::Type{HydroGenerator},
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
    tmp = HydroGenerator(
        i,
        time_profile(node["capacity"], 𝒯),
        get_pq_curve(
            PQ_MAP[node["pq_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        match_resource(node["electricity_resource"], 𝒫),
        match_resource(node["water_resource"], 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )
    return tmp
end
function INP.create_single_node(
    nodetype::Type{HydroPump},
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
    tmp = HydroPump(
        i,
        time_profile(node["capacity"], 𝒯),
        get_pq_curve(
            PQ_MAP[node["pq_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        match_resource(node["electricity_resource"], 𝒫),
        match_resource(node["water_resource"], 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )
    return tmp
end
function INP.create_single_node(
    nodetype::Type{Battery},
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
    tmp = Battery{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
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
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            node,
            "discharge",
            𝒯,
            storyline,
        ),
        match_resource(node["stored_resource"], 𝒫),
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
        get_battery_life(
            BAT_LIFE_MAP[node["battery_life_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
function INP.create_single_node(
    nodetype::Type{ReserveBattery},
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
    tmp = ReserveBattery{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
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
        INP.get_stor_params(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            node,
            "discharge",
            𝒯,
            storyline,
        ),
        match_resource(node["stored_resource"], 𝒫),
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
        get_battery_life(
            BAT_LIFE_MAP[node["battery_life_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        ResourceCarrier[match_resource(p, 𝒫) for p ∈ node["reserve_up"]],
        ResourceCarrier[match_resource(p, 𝒫) for p ∈ node["reserve_down"]],
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function get_pq_curve(
    pq_type::Type{PqPoints},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return PqPoints(node["pq_power_level"], node["pq_discharge_level"])
end

function get_battery_life(
    bat_type::Type{InfLife},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return InfLife()
end
function get_battery_life(
    bat_type::Type{CycleLife},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    # Extract the time structure
    𝒯 = get_time_struct(casedata)

    return CycleLife(
        node["battery_life_cycles"],
        node["battery_life_degradation"],
        time_profile(node["battery_life_stack_cost"], 𝒯),
    )
end
