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
function INP.create_single_node(
    nodetype::Type{SimpleHydrogenStorage},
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
    tmp = SimpleHydrogenStorage{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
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
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
        node["discharge_to_charge"],
        node["level_to_charge"],
    )

    return tmp
end
function INP.create_single_node(
    nodetype::Type{HydrogenStorage},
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
    tmp = HydrogenStorage{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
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
        resource_match(node["electricity_resource"], 𝒫),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
        node["discharge_to_charge"],
        node["level_to_charge"],
        node["pressure_minimum"],
        node["pressure_charge"],
        node["pressure_maximum"],
    )

    return tmp
end
function INP.create_single_node(
    nodetype::Type{Reformer},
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

    if haskey(node, "ramp_parameter_type")
        ramp_type = RAMP_MAP[node["ramp_parameter_type"]]
    else
        ramp_type = RampNone
    end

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
        get_commit_parameters(node, storyline, "startup", 𝒯),
        get_commit_parameters(node, storyline, "shutdown", 𝒯),
        get_commit_parameters(node, storyline, "offline", 𝒯),
        get_ramp_parameters(node, storyline, ramp_type, 𝒯),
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

function get_ramp_parameters(
    node,
    storyline::AbstractStoryline,
    _::Type{RampBi},
    𝒯::TimeStructure
)
    bool_ramp = haskey(node, "ramp_limit")
    bool_up = haskey(node, "ramp_limit_up")
    bool_down = haskey(node, "ramp_limit_down")
    if bool_ramp && (!bool_up || !bool_down)
        tmp = RampBi(time_profile(node["ramp_limit"], 𝒯))
    elseif bool_up && bool_down
        tmp = RampBi(
            time_profile(node["ramp_limit_up"], 𝒯),
            time_profile(node["ramp_limit_down"], 𝒯),
        )
    end
    return tmp
end
function get_ramp_parameters(
    node,
    storyline::AbstractStoryline,
    _::Type{RampUp},
    𝒯::TimeStructure,
)
    bool_ramp = haskey(node, "ramp_limit")
    bool_up = haskey(node, "ramp_limit_up")
    if bool_ramp && !bool_up
        tmp = RampUp(time_profile(node["ramp_limit"], 𝒯))
    else
        tmp = RampUp(
            time_profile(node["ramp_limit_up"], 𝒯),
        )
    end
    return tmp
end
function get_ramp_parameters(
    node,
    storyline::AbstractStoryline,
    _::Type{RampDown},
    𝒯::TimeStructure,
    )
    bool_ramp = haskey(node, "ramp_limit")
    bool_down = haskey(node, "ramp_limit_down")
    if bool_ramp && !bool_down
        tmp = RampDown(time_profile(node["ramp_limit"], 𝒯))
    else
        tmp = RampDown(
            time_profile(node["ramp_limit_down"], 𝒯),
        )
    end
    return tmp
end
function get_ramp_parameters(
    node,
    storyline::AbstractStoryline,
    _::Type{RampNone},
    𝒯::TimeStructure,
)
    return RampNone()
end

function get_commit_parameters(
    node,
    storyline::AbstractStoryline,
    str::String,
    𝒯::TimeStructure
)
    return CommitParameters(
        time_profile(node["commit_" * str * "_OPEX"], 𝒯),
        time_profile(node["commit_" * str * "_time"], 𝒯),
    )
end
