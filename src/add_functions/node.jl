"""
    create_nodes(
        prefix::String,
        case_data::AbstractCaseData,
        case_desc::Union{AbstractCaseDesc,AbstractElementDesc},
        modeltype::EnergyModel,
    )

Returns a `Vector{Node}` consisting of all nodes in the specified `case_desc`.
The nodes utilize the id specified in the YAML file with a given `prefix`.
"""
function create_nodes(
    prefix::String,
    case_data::AbstractCaseData,
    case_desc::Union{AbstractCaseDesc,AbstractElementDesc},
    modeltype::EnergyModel,
)
    # Instantiate the vector
    𝒩 = EMB.Node[]

    # Create all specified nodes
    for (id, node_data) ∈ get_nodes(case_desc)
        push!(
            𝒩,
            create_single_node(
                map_type(NODE_MAP, node_data, "type"),
                prefix * "$(id)",
                node_data,
                case_data,
                storyline(case_data),
                modeltype,
            ),
        )
    end
    return 𝒩
end

"""
    create_single_node(node_type::Type{...}, id, node_data::Dict, case_data::AbstractCaseData, storyline::AbstractStoryline, modeltype::EnergyModel)

Returns a single node of the given `node_type` with the data provided in node. The function
can be redispatched for specific storylines or cases.

## Arguments
- `node_type::Type{...}` is the corresponding node type. If you specify a new node, you have
  to change the dispatch to, *e.g.*, `Type{NonDisRES}` for a `NonDisRES` node.
- `id` is the name/id of the node.
- `node_data::Dict` is the dictionary with the specific information of the node.
- `case_data::AbstractCaseData` is the case data. It is necessary to include it to extract
  the used time structure and resources.
- `storyline::AbstractStoryline` is the used storyline. It is not used in default, but can
  be used for changing all instances of a node type within a `Storyline`. In this case, it
  is necessary to create a new method.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.

It is implemented for the default types of `EnergyModelsBase`, that is:
- [`Availability`](@extref EnergyModelsBase.Availability),
- [`RefSource`](@extref EnergyModelsBase.RefSource),
- [`RefNetworkNode`](@extref EnergyModelsBase.RefNetworkNode),
- [`RefStorage`](@extref EnergyModelsBase.RefStorage), and
- [`RefSink`](@extref EnergyModelsBase.RefSink).

If you have created a new nodal description, it is necessary that you add a method to this
function. A subtype of `Availability`, `Source`, `NetworkNode`, `Storage`, or `Sink` without
its own method is created with the fields of the corresponding reference type
(`GenAvailability`, `RefSource`, `RefNetworkNode`, `RefStorage`, or `RefSink`) and a
warning, see [`_warn_type`](@ref).
"""
function create_single_node(
    node_type::Type{<:Availability},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the resources
    𝒫 = get_products(case_data)

    # Warn if the node is created with the fields of a `GenAvailability`
    _warn_type(node_type, GenAvailability, id)

    # Create the node – fall back to all products when `resources` is not specified
    if haskey(node_data, "resources")
        res = Resource[match_resource(p, 𝒫) for p ∈ node_data["resources"]]
    else
        res = collect(𝒫)
    end
    T = typejoin(typeof.(res)...)
    tmp = node_type(
        id,
        Vector{T}(res),
    )

    return tmp
end
function create_single_node(
    node_type::Type{<:Source},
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

    # Warn if the node is created with the fields of a `RefSource`
    _warn_type(node_type, RefSource, id)

    # Create the node
    return node_type(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
end
function create_single_node(
    node_type::Type{<:NetworkNode},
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

    # Warn if the node is created with the fields of a `RefNetworkNode`
    _warn_type(node_type, RefNetworkNode, id)

    # Create the node
    return node_type(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
end
function create_single_node(
    node_type::Type{<:Storage{T} where T},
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

    # Warn if the node is created with the fields of a `RefStorage`
    _warn_type(node_type, RefStorage, id)

    # Create the node
    return node_type{map_type(STORAGEBEHAVIOR_MAP, node_data, "storage_behavior")}(
        id,
        get_stor_params("charge", node_data, dir_data, 𝒯, storyline),
        get_stor_params("level", node_data, dir_data, 𝒯, storyline),
        match_resource(node_data["resource_stored"], 𝒫),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
end
function create_single_node(
    node_type::Type{<:Sink},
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

    # Warn if the node is created with the fields of a `RefSink`
    _warn_type(node_type, RefSink, id)

    # Create the node
    return node_type(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        Dict(
            :surplus => time_profile(node_data["penalty_surplus"], 𝒯, dir_data),
            :deficit => time_profile(node_data["penalty_deficit"], 𝒯, dir_data),
        ),
        resource_dict(Dict(node_data["input"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
end

"""
    get_stor_params(capacity::String, node_data::Dict, dir_data::String, 𝒯::TimeStructure, storyline::AbstractStoryline)
    get_stor_params(
        stor_params_type::Type{...},
        capacity::String,
        node_data::Dict,
        dir_data::String,
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
    )

Returns a [`AbstractStorageParameters`](@extref EnergyModelsBase.AbstractStorageParameters)
based on the provided `stor_params_type` and `capacity` string.

Without `stor_params_type`, the type is read from the field `<capacity>_parameters_type` of
`node_data` through `STORAGEPARAMETERS_MAP`, so that new storage parameter types only
require a method with `stor_params_type`.

# Arguments
- `stor_params_type::Type{...}` is the specified storage parameter type.
- `capacity::String` is the chosen capacity.
- `node_data::Dict` is the dictionary with the specific information of the node.
- `dir_data::String` is the absolute path of the main directory.
- `𝒯::TimeStructure` is the time structure of the case.
- `storyline::AbstractStoryline` is the used storyline. It is not used in default, but can
  be used for changing all instances of a node type within a `Storyline`. In this case, it
  is necessary to create a new method.

It is implemented for the default types of `EnergyModelsBase`, that is:
- [`StorCap`](@extref EnergyModelsBase.StorCap),
- [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
- [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
- [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
- [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
"""
function get_stor_params(
    capacity::String,
    node_data::Dict,
    dir_data::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    stor_params_type =
        map_type(STORAGEPARAMETERS_MAP, node_data, capacity * "_parameters_type")
    return get_stor_params(stor_params_type, capacity, node_data, dir_data, 𝒯, storyline)
end
function get_stor_params(
    stor_params_type::Type{StorCapOpex},
    capacity::String,
    node_data::Dict,
    dir_data::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return StorCapOpex(
        time_profile(node_data[capacity*"_capacity"], 𝒯, dir_data),
        time_profile(node_data[capacity*"_OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data[capacity*"_OPEX_fixed"], 𝒯, dir_data),
    )
end
function get_stor_params(
    stor_params_type::Type{StorCap},
    capacity::String,
    node_data::Dict,
    dir_data::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return StorCap(time_profile(node_data[capacity*"_capacity"], 𝒯, dir_data))
end
function get_stor_params(
    stor_params_type::Type{StorCapOpexVar},
    capacity::String,
    node_data::Dict,
    dir_data::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return StorCapOpexVar(
        time_profile(node_data[capacity*"_capacity"], 𝒯, dir_data),
        time_profile(node_data[capacity*"_OPEX_variable"], 𝒯, dir_data),
    )
end
function get_stor_params(
    stor_params_type::Type{StorCapOpexFixed},
    capacity::String,
    node_data::Dict,
    dir_data::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return StorCapOpexFixed(
        time_profile(node_data[capacity*"_capacity"], 𝒯, dir_data),
        time_profile(node_data[capacity*"_OPEX_fixed"], 𝒯, dir_data),
    )
end
function get_stor_params(
    stor_params_type::Type{StorOpexVar},
    capacity::String,
    node_data::Dict,
    dir_data::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    return StorOpexVar(
        time_profile(node_data[capacity*"_OPEX_variable"], 𝒯, dir_data),
    )
end
