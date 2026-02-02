function EMInp.create_single_node(
    node_type::Type{NonDisRES},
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
    tmp = NonDisRES(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        time_profile(node_data["profile"], 𝒯, dir_data),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )

    return tmp
end
function EMInp.create_single_node(
    node_type::Type{HydroStor},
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
    tmp = HydroStor{EMInp.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
        id,
        get_stor_params(
            EMInp.STORAGEPARAMETERS_MAP[node_data["level_parameters_type"]],
            "level",
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        get_stor_params(
            EMInp.STORAGEPARAMETERS_MAP[node_data["discharge_parameters_type"]],
            "discharge",
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        time_profile(node_data["level_initial"], 𝒯, dir_data),
        time_profile(node_data["level_inflow"], 𝒯, dir_data),
        time_profile(node_data["level_min"], 𝒯, dir_data),
        match_resource(node_data["resource_stored"], 𝒫),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )

    return tmp
end
function EMInp.create_single_node(
    node_type::Type{PumpedHydroStor},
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
    tmp = PumpedHydroStor{EMInp.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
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
        get_stor_params(
            EMInp.STORAGEPARAMETERS_MAP[node_data["discharge_parameters_type"]],
            "discharge",
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        time_profile(node_data["level_initial"], 𝒯, dir_data),
        time_profile(node_data["level_inflow"], 𝒯, dir_data),
        time_profile(node_data["level_min"], 𝒯, dir_data),
        match_resource(node_data["resource_stored"], 𝒫),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )

    return tmp
end
function EMInp.create_single_node(
    node_type::Type{HydroReservoir},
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
    tmp = HydroReservoir{EMInp.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
        id,
        get_stor_params(
            EMInp.STORAGEPARAMETERS_MAP[node_data["level_parameters_type"]],
            "level",
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        time_profile(node_data["level_inflow"], 𝒯, dir_data),
        match_resource(node_data["resource_stored"], 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
    return tmp
end
function EMInp.create_single_node(
    node_type::Type{HydroGate},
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
    tmp = HydroGate(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        match_resource(node_data["resource_water"], 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
    return tmp
end
function EMInp.create_single_node(
    node_type::Type{HydroGenerator},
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
    tmp = HydroGenerator(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        get_pq_curve(
            PQ_MAP[node_data["pq_type"]],
            node_data,
            𝒫,
            𝒯,
            storyline,
        ),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        match_resource(node_data["resource_electricity"], 𝒫),
        match_resource(node_data["resource_water"], 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
    return tmp
end
function EMInp.create_single_node(
    node_type::Type{HydroPump},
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
    tmp = HydroPump(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        get_pq_curve(
            PQ_MAP[node_data["pq_type"]],
            node_data,
            𝒫,
            𝒯,
            storyline,
        ),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        match_resource(node_data["resource_electricity"], 𝒫),
        match_resource(node_data["resource_water"], 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
    return tmp
end
function EMInp.create_single_node(
    node_type::Type{Battery},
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
    tmp = Battery{EMInp.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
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
        get_stor_params(
            EMInp.STORAGEPARAMETERS_MAP[node_data["discharge_parameters_type"]],
            "discharge",
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        match_resource(node_data["resource_stored"], 𝒫),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        get_battery_life(
            BAT_LIFE_MAP[node_data["battery_life_type"]],
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        create_data(node_type, node_data, case_data, modeltype),
    )

    return tmp
end
function EMInp.create_single_node(
    node_type::Type{ReserveBattery},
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
    tmp = ReserveBattery{EMInp.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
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
        get_stor_params(
            EMInp.STORAGEPARAMETERS_MAP[node_data["discharge_parameters_type"]],
            "discharge",
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        match_resource(node_data["resource_stored"], 𝒫),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        get_battery_life(
            BAT_LIFE_MAP[node_data["battery_life_type"]],
            node_data,
            dir_data,
            𝒯,
            storyline,
        ),
        ResourceCarrier[match_resource(p, 𝒫) for p ∈ node_data["reserve_up"]],
        ResourceCarrier[match_resource(p, 𝒫) for p ∈ node_data["reserve_down"]],
        create_data(node_type, node_data, case_data, modeltype),
    )

    return tmp
end

function get_pq_curve(
    _::Type{PqPoints},
    node_data::Dict,
    𝒫::Vector{<:Resource},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return PqPoints(node_data["pq_power_level"], node_data["pq_discharge_level"])
end

function get_battery_life(
    _::Type{InfLife},
    node_data::Dict,
    dir_data::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return InfLife()
end
function get_battery_life(
    _::Type{CycleLife},
    node_data::Dict,
    dir_data::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return CycleLife(
        node_data["battery_life_cycles"],
        node_data["battery_life_degradation"],
        time_profile(node_data["battery_life_stack_cost"], 𝒯, dir_data),
    )
end
