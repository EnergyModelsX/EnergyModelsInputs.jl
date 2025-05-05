function INP.create_single_node(
    node_type::Union{Type{SimpleElectrolyzer},Type{Electrolyzer}},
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
        time_profile(node_data["OPEX_variable"], 𝒯),
        time_profile(node_data["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
        get_load_limits(LOAD_MAP[node_data["load_limits_type"]], node_data, 𝒯, storyline),
        node_data["degradation_rate"],
        time_profile(node_data["stack_replacement_cost"], 𝒯),
        node_data["stack_lifetime"],
    )

    return tmp
end
function INP.create_single_node(
    node_type::Type{SimpleHydrogenStorage},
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
    tmp = SimpleHydrogenStorage{INP.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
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
        resource_dict(Dict(node_data["output"]), 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
        node_data["discharge_to_charge"],
        node_data["level_to_charge"],
    )

    return tmp
end
function INP.create_single_node(
    node_type::Type{HydrogenStorage},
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
    tmp = HydrogenStorage{INP.STORAGEBEHAVIOR_MAP[node_data["storage_behavior"]]}(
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
        match_resource(node_data["electricity_resource"], 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
        node_data["discharge_to_charge"],
        node_data["level_to_charge"],
        node_data["pressure_minimum"],
        node_data["pressure_charge"],
        node_data["pressure_maximum"],
    )

    return tmp
end
function INP.create_single_node(
    node_type::Type{Reformer},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)

    if haskey(node_data, "ramp_parameter_type")
        ramp_type = RAMP_MAP[node_data["ramp_parameter_type"]]
    else
        ramp_type = RampNone
    end

    # Create the node
    tmp = node_type(
        id,
        time_profile(node_data["capacity"], 𝒯),
        time_profile(node_data["OPEX_variable"], 𝒯),
        time_profile(node_data["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        INP.create_extradatas(node_data, node_type, modeltype, case_data),
        get_load_limits(LOAD_MAP[node_data["load_limits_type"]], node_data, 𝒯, storyline),
        get_commit_parameters("startup", node_data, 𝒯, storyline),
        get_commit_parameters("shutdown", node_data, 𝒯, storyline),
        get_commit_parameters("offline", node_data, 𝒯, storyline),
        get_ramp_parameters(ramp_type, node_data, 𝒯, storyline),
    )
    return tmp
end

function get_load_limits(
    _::Type{LoadLimits},
    node_data::Dict,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return LoadLimits(
        node_data["minimum_load"],
        node_data["maximum_load"],
    )
end

function get_ramp_parameters(
    _::Type{RampBi},
    node_data::Dict,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    bool_ramp = haskey(node_data, "ramp_limit")
    bool_up = haskey(node_data, "ramp_limit_up")
    bool_down = haskey(node_data, "ramp_limit_down")
    if bool_ramp && (!bool_up || !bool_down)
        tmp = RampBi(time_profile(node_data["ramp_limit"], 𝒯))
    elseif bool_up && bool_down
        tmp = RampBi(
            time_profile(node_data["ramp_limit_up"], 𝒯),
            time_profile(node_data["ramp_limit_down"], 𝒯),
        )
    end
    return tmp
end
function get_ramp_parameters(
    _::Type{RampUp},
    node_data::Dict,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    bool_ramp = haskey(node_data, "ramp_limit")
    bool_up = haskey(node_data, "ramp_limit_up")
    if bool_ramp && !bool_up
        tmp = RampUp(time_profile(node_data["ramp_limit"], 𝒯))
    else
        tmp = RampUp(
            time_profile(node_data["ramp_limit_up"], 𝒯),
        )
    end
    return tmp
end
function get_ramp_parameters(
    _::Type{RampDown},
    node_data::Dict,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    bool_ramp = haskey(node_data, "ramp_limit")
    bool_down = haskey(node_data, "ramp_limit_down")
    if bool_ramp && !bool_down
        tmp = RampDown(time_profile(node_data["ramp_limit"], 𝒯))
    else
        tmp = RampDown(
            time_profile(node_data["ramp_limit_down"], 𝒯),
        )
    end
    return tmp
end
function get_ramp_parameters(
    _::Type{RampNone},
    node_data::Dict,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return RampNone()
end

function get_commit_parameters(
    str::String,
    node_data::Dict,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return CommitParameters(
        time_profile(node_data["commit_"*str*"_OPEX"], 𝒯),
        time_profile(node_data["commit_"*str*"_time"], 𝒯),
    )
end
