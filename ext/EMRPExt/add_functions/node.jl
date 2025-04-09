function INP.create_single_node(
    nodetype::Type{NonDisRES},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = NonDisRES(
        i,
        time_profile(node["capacity"], INP.time_structure(casedata)),
        time_profile(node["profile"], INP.time_structure(casedata)),
        time_profile(node["OPEX_variable"], INP.time_structure(casedata)),
        time_profile(node["OPEX_fixed"], INP.time_structure(casedata)),
        resource_dict(Dict(node["output"]), INP.products(casedata)),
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
    tmp = HydroStor{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        INP.get_level_parameters(
            INP.STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        INP.get_discharge_parameters(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["level_initial"], INP.time_structure(casedata)),
        time_profile(node["level_inflow"], INP.time_structure(casedata)),
        time_profile(node["level_min"], INP.time_structure(casedata)),
        resource_match(node["stored_resource"], INP.products(casedata)),
        resource_dict(Dict(node["input"]), INP.products(casedata)),
        resource_dict(Dict(node["output"]), INP.products(casedata)),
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
    tmp = PumpedHydroStor{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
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
        INP.get_discharge_parameters(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["level_initial"], INP.time_structure(casedata)),
        time_profile(node["level_inflow"], INP.time_structure(casedata)),
        time_profile(node["level_min"], INP.time_structure(casedata)),
        resource_match(node["stored_resource"], INP.products(casedata)),
        resource_dict(Dict(node["input"]), INP.products(casedata)),
        resource_dict(Dict(node["output"]), INP.products(casedata)),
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
    tmp = HydroReservoir{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        INP.get_level_parameters(
            INP.STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["level_inflow"], INP.time_structure(casedata)),
        resource_match(node["stored_resource"], INP.products(casedata)),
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
    tmp = HydroGate(
        i,
        time_profile(node["capacity"], INP.time_structure(casedata)),
        time_profile(node["OPEX_variable"], INP.time_structure(casedata)),
        time_profile(node["OPEX_fixed"], INP.time_structure(casedata)),
        resource_match(node["water_resource"], INP.products(casedata)),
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
    tmp = HydroGenerator(
        i,
        time_profile(node["capacity"], INP.time_structure(casedata)),
        get_pq_curve(
            PQ_MAP[node["pq_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["OPEX_variable"], INP.time_structure(casedata)),
        time_profile(node["OPEX_fixed"], INP.time_structure(casedata)),
        resource_match(node["electricity_resource"], INP.products(casedata)),
        resource_match(node["water_resource"], INP.products(casedata)),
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
    tmp = HydroPump(
        i,
        time_profile(node["capacity"], INP.time_structure(casedata)),
        get_pq_curve(
            PQ_MAP[node["pq_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["OPEX_variable"], INP.time_structure(casedata)),
        time_profile(node["OPEX_fixed"], INP.time_structure(casedata)),
        resource_match(node["electricity_resource"], INP.products(casedata)),
        resource_match(node["water_resource"], INP.products(casedata)),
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
    # Extract specific data from the case
    𝒯 = INP.time_structure(casedata)
    𝒫 = INP.products(casedata)

    tmp = Battery{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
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
        INP.get_discharge_parameters(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        resource_match(node["stored_resource"], 𝒫),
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
    # Extract specific data from the case
    𝒯 = INP.time_structure(casedata)
    𝒫 = INP.products(casedata)

    tmp = ReserveBattery{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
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
        INP.get_discharge_parameters(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        resource_match(node["stored_resource"], 𝒫),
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
        ResourceCarrier[resource_match(p, 𝒫) for p ∈ node["reserve_up"]],
        ResourceCarrier[resource_match(p, 𝒫) for p ∈ node["reserve_down"]],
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
    # Extract specific data from the case
    𝒯 = INP.time_structure(casedata)

    return CycleLife(
        node["battery_life_cycles"],
        node["battery_life_degradation"],
        time_profile(node["battery_life_stack_cost"], 𝒯),
    )
end
