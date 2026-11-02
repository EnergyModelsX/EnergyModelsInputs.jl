"""
    create_resources(dir_data::String, dir_dest::String, 𝒯::TimeStructure, storyline::AbstractStoryline, case_type::AbstractInputCase)

This function reads the products to be used in the case from the file `resources.yml`
contained in a subfolder of the given folder.
"""
function create_resources(
    dir_data::String,
    dir_dest::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    case_type::AbstractInputCase,
)
    # Load the resource data
    data = YAML.load_file(joinpath(dir_dest, "resources.yml"))

    # Create all resources
    𝒫 = Resource[]
    for (id, p_data) ∈ pairs(data)
        push!(
            𝒫,
            create_single_resource(
                map_type(RESOURCE_MAP, p_data, "type"),
                p_data,
                dir_data,
                id,
                𝒯,
                storyline,
                case_type,
            ),
        )
    end
    return 𝒫
end

"""
    create_single_resource(res_type::Type{...}, p_data::Dict, dir_data::String, id, 𝒯::TimeStructure, storyline::AbstractStoryline, case_type::AbstractInputCase)

Returns a single resource of the given `res_type` with the data provided in `p_data`.
The function can be redispatched for specific storylines or cases.

# Arguments
- `res_type::Type{...}` is the corresponding resource type. If you specify a new resource,
  you must specify a new method for this function.
- `p_data` is the dictionary with the specific information of the resource.
- `dir_data::String` is the absolute path of the main directory.
- `id` is the name/id of the resource.
- `𝒯` is the timestructure of the case.
- `storyline` is the used storyline. It is not used in default, but can be used for changing
  all instances of a node type within a `Storyline`. In this case, it is necessary to create
  a new method.
- `case_type` is the case type. It is currently not used.

The default implementation supports the default types of `EnergyModelsBase`, that is:
- `ResourceEmit`, and
- `ResourceCarrier`.

!!! warning "New Resource types"
    If you create a new `Resource` type with differing fields, it is important that you
    create a new method for this function. Otherwise, you will receive an error as the
    fields have changed.
"""
function create_single_resource(
    res_type::Type{<:Resource},
    p_data::Dict,
    dir_data::String,
    id,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    case_type::AbstractInputCase,
)
    return res_type(
        id,
        p_data["co2_intensity"],
    )
end
