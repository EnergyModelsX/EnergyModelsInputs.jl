"""
    create_resources(folder, storyline::AbstractStoryline)

This function reads the products to be used in the case from the file `resources.yml`
contained in a subfolder of the given folder. It first checks for a subfolder of the
same name as the storyline, then checks in the default subfolder.
"""
function create_resources(folder, storyline::AbstractStoryline, 𝒯, casetype)
    data = YAML.load_file(joinpath(folder, "resources.yml"))

    𝒫 = Resource[]
    for (id, res) ∈ pairs(data)
        push!(
            𝒫,
            create_single_resource(
                RESOURCE_MAP[res["type"]],
                res,
                id,
                𝒯,
                storyline,
                casetype,
            ),
        )
    end

    return 𝒫
end

"""
    create_single_resource(
        resourcetype::Type{...},
        res,
        id,
        𝒯
        storyline::AbstractStoryline,
        casetype,
    )

Returns a single resource of the given `resourcetype` with the data provided in res.
The function can be redispatched for specific storylines or cases.

# Arguments
- `resourcetype::Type{...}` is the corresponding resource type. If you specify a new
  resource, you must specify a new method for this function.
- `res` is the dictionary with the specific information of the resource.
- `id` is the name/id of the resource.
- `𝒯` is the timestructure of the case.
- `storyline` is the used storyline. It is not used in default, but can be used for changing
  all instances of a node type within a `Storyline`. In this case, it is necessary to create
  a new method.
- `casetype` is the case type. It is currently not used.

The default implementation supports the default types of `EnergyModelsBase`, that is:
- `ResourceEmit`, and
- `ResourceCarrier`.

!!! warning "New Resource types"
    If you create a new `Resource` type with differing fields, it is important that you
    create a new method for this function. Otherwise, you will receive an error as the
    fields have changed.
"""
function create_single_resource(
    resourcetype::Type{<:Resource},
    res,
    id,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    casetype,
)
    return resourcetype(
        id,
        res["co2_intensity"],
    )
end
