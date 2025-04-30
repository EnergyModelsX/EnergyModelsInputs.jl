"""
    create_nodes(casedata, modeltype::EnergyModel)

This function creates nodes based on the casedata read from the merged input file.
"""
function create_nodes(casedata, modeltype::EnergyModel)
    𝒩 = EMB.Node[]

    for (id, tech) ∈ get_nodes(casedata)
        push!(
            𝒩,
            create_single_node(
                NODE_MAP[tech["type"]],
                casedata,
                tech,
                id,
                storyline(casedata),
                modeltype,
                case(casedata),
            ),
        )
    end
    if isempty(filter(n -> isa(n, Availability), 𝒩))
        push!(
            𝒩,
            GenAvailability("Availability", get_products(casedata)),
        )
    end
    return 𝒩
end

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
    # Extract the resources
    𝒫 = get_products(casedata)

    # Create the node
    tmp = nodetype(
        i,
        Resource[match_resource(p, 𝒫) for p ∈ node["resources"]],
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
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the node
    tmp = RefSource(
        i,
        time_profile(node["capacity"], 𝒯),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node["output"]), 𝒫),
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
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the node
    tmp = RefNetworkNode(
        i,
        time_profile(node["capacity"], 𝒯),
        time_profile(node["OPEX_variable"], 𝒯),
        time_profile(node["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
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
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the node
    tmp = RefStorage{STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        get_stor_params(
            STORAGEPARAMETERS_MAP[node["charge_parameters_type"]],
            node,
            "charge",
            𝒯,
            storyline,
        ),
        get_stor_params(
            STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            node,
            "level",
            𝒯,
            storyline,
        ),
        match_resource(node["stored_resource"], 𝒫),
        resource_dict(Dict(node["input"]), 𝒫),
        resource_dict(Dict(node["output"]), 𝒫),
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
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the node
    tmp = RefSink(
        i,
        time_profile(node["capacity"], 𝒯),
        Dict(
            :surplus => time_profile(node["penalty_surplus"], 𝒯),
            :deficit => time_profile(node["penalty_deficit"], 𝒯),
        ),
        resource_dict(Dict(node["input"]), 𝒫),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function get_stor_params(
    stor_params_type::Type{StorCapOpex},
    node,
    capacity::String,
    𝒯::TimeStructure,
    storyline,
)
    return StorCapOpex(
        time_profile(node[capacity * "_capacity"], 𝒯),
        time_profile(node[capacity * "_OPEX_variable"], 𝒯),
        time_profile(node[capacity * "_OPEX_fixed"], 𝒯),
    )
end

function get_stor_params(
    stor_params_type::Type{StorCap},
    node,
    capacity::String,
    𝒯::TimeStructure,
    storyline,
)
    return StorCap(time_profile(node[capacity * "_capacity"], 𝒯))
end

function get_stor_params(
    stor_params_type::Type{StorCapOpexVar},
    node,
    capacity::String,
    𝒯::TimeStructure,
    storyline,
)
    return StorCapOpexVar(
        time_profile(node[capacity * "_capacity"], 𝒯),
        time_profile(node[capacity * "_OPEX_variable"], 𝒯),
    )
end

function get_stor_params(
    stor_params_type::Type{StorCapOpexFixed},
    node,
    capacity::String,
    𝒯::TimeStructure,
    storyline,
)
    return StorCapOpexFixed(
        time_profile(node[capacity * "_capacity"], 𝒯),
        time_profile(node[capacity * "_OPEX_fixed"], 𝒯),
    )
end

function get_stor_params(
    stor_params_type::Type{StorOpexVar},
    node,
    capacity::String,
    𝒯::TimeStructure,
    storyline,
)
    return StorOpexVar(time_profile(node[capacity * "_OPEX_variable"], 𝒯))
end
