
"""
    create_single_node(
        nodetype::Type{...},
        casedata,
        node,
        i,
        storyline::AbstractStoryline,
        modeltype::EnergyModel,
        casetype,
    )

Returns a single node of the given `nodetype` with the data provided in node. The function can
be redispatched for specific storylines or cases.

# Arguments
- `nodetype::Type{...}` is the corresponding node type. If you specify a new node, you have
  to change the dispatch to, *e.g.*, `Type{NonDisRES}` for a `NonDisRES` node.
- `casedata` is the case data. It is necessary to include it to extract the used time structure.
- `node` is the dictionary with the specific information of the node.
- `i` is the name/id of the node.
- `storyline` is the used storyline. It is not used in default, but can be used for changing
  all instances of a node type within a `Storyline`. In this case, it is necessary to create
  a new method.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.
- `casetype` is the case type. It is currently not used.


It is implemented for the default types of `EnergyModelsBase`, that is:
- `GenAvailability`,
- `RefSource`,
- `RefNetworkNode`,
- `RefStorage`, and
- `RefSink`.

If you have created a new nodal description, it is necessary that you add a method to this
function.
"""
function create_single_node(
    nodetype::Type{<:Availability},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = nodetype(
        i,
        Resource[resource_match(p, products(casedata)) for p ∈ node["resources"]],
    )

    return tmp
end
function create_single_node(
    nodetype::Type{RefSource},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = RefSource(
        i,
        time_profile(node["capacity"], time_structure(casedata)),
        time_profile(node["OPEX_variable"], time_structure(casedata)),
        time_profile(node["OPEX_fixed"], time_structure(casedata)),
        resource_dict(Dict(node["output"]), products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
function create_single_node(
    nodetype::Type{RefNetworkNode},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = RefNetworkNode(
        i,
        time_profile(node["capacity"], time_structure(casedata)),
        time_profile(node["OPEX_variable"], time_structure(casedata)),
        time_profile(node["OPEX_fixed"], time_structure(casedata)),
        resource_dict(Dict(node["input"]), products(casedata)),
        resource_dict(Dict(node["output"]), products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
function create_single_node(
    nodetype::Type{RefStorage},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = RefStorage{STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        get_charge_parameters(
            STORAGEPARAMETERS_MAP[node["charge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        get_level_parameters(
            STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        resource_match(node["stored_resource"], products(casedata)),
        resource_dict(Dict(node["input"]), products(casedata)),
        resource_dict(Dict(node["output"]), products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
function create_single_node(
    nodetype::Type{RefSink},
    casedata,
    node,
    i,
    storyline,
    modeltype::EnergyModel,
    casetype,
)
    map = Dict("penalty_surplus" => :surplus, "penalty_deficit" => :deficit)
    tmp = RefSink(
        i,
        time_profile(node["capacity"], time_structure(casedata)),
        Dict(
            :surplus => time_profile(node["penalty_surplus"], time_structure(casedata)),
            :deficit => time_profile(node["penalty_deficit"], time_structure(casedata)),
        ),
        resource_dict(Dict(node["input"]), products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function get_charge_parameters(
    storparam_type::Type{StorCapOpex},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpex(
        time_profile(node["charge_capacity"], time_structure(casedata)),
        time_profile(node["charge_OPEX_fixed"], time_structure(casedata)),
        time_profile(node["charge_OPEX_variable"], time_structure(casedata)))
end

function get_charge_parameters(
    storparam_type::Type{StorCap},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCap(
        time_profile(node["charge_capacity"], time_structure(casedata)))
end

function get_charge_parameters(
    storparam_type::Type{StorCapOpexVar},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpexVar(
        time_profile(node["charge_capacity"], time_structure(casedata)),
        time_profile(node["charge_OPEX_variable"], time_structure(casedata)))
end

function get_charge_parameters(
    storparam_type::Type{StorCapOpexFixed},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpexFixed(
        time_profile(node["charge_capacity"], time_structure(casedata)),
        time_profile(node["charge_OPEX_fixed"], time_structure(casedata)))
end

function get_charge_parameters(
    storparam_type::Type{StorOpexVar},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorOpexVar(
        time_profile(node["charge_OPEX_variable"], time_structure(casedata)))
end

function get_level_parameters(
    storparam_type::Type{StorCapOpex},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpex(
        time_profile(node["level_capacity"], time_structure(casedata)),
        time_profile(node["level_OPEX_fixed"], time_structure(casedata)),
        time_profile(node["level_OPEX_variable"], time_structure(casedata)))
end

function get_level_parameters(
    storparam_type::Type{StorCap},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCap(
        time_profile(node["level_capacity"], time_structure(casedata)))
end

function get_level_parameters(
    storparam_type::Type{StorCapOpexVar},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpexVar(
        time_profile(node["level_capacity"], time_structure(casedata)),
        time_profile(node["level_OPEX_variable"], time_structure(casedata)))
end

function get_level_parameters(
    storparam_type::Type{StorCapOpexFixed},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpexFixed(
        time_profile(node["level_capacity"], time_structure(casedata)),
        time_profile(node["level_OPEX_fixed"], time_structure(casedata)))
end

function get_discharge_parameters(
    storparam_type::Type{StorCapOpex},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpex(
        time_profile(node["discharge_capacity"], time_structure(casedata)),
        time_profile(node["discharge_OPEX_fixed"], time_structure(casedata)),
        time_profile(node["discharge_OPEX_variable"], time_structure(casedata)))
end

function get_discharge_parameters(
    storparam_type::Type{StorCap},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCap(
        time_profile(node["discharge_capacity"], time_structure(casedata)))
end

function get_discharge_parameters(
    storparam_type::Type{StorCapOpexVar},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpexVar(
        time_profile(node["discharge_capacity"], time_structure(casedata)),
        time_profile(node["discharge_OPEX_variable"], time_structure(casedata)))
end

function get_discharge_parameters(
    storparam_type::Type{StorCapOpexFixed},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorCapOpexFixed(
        time_profile(node["discharge_capacity"], time_structure(casedata)),
        time_profile(node["discharge_OPEX_fixed"], time_structure(casedata)))
end

function get_discharge_parameters(
    storparam_type::Type{StorOpexVar},
    casedata,
    node,
    storyline,
    modeltype,
    casetype,
)
    return StorOpexVar(
        time_profile(node["discharge_OPEX_variable"], time_structure(casedata)))
end
