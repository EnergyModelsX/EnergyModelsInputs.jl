# [How to](@id how_to)
## [Expand to work with other packages](@id how_to-expand)

This package implements the necessary classes for the packages `EnergyModelsBase`, `EnergyModelsGeography`, and `EnergyModelsInvestments`.
To use this package with other packages, it is necessary to add an extension to your package including:

- a mapping dictionary, making the link between the strings used in the input file and the types defined by your package and
- the necessary functions to create the instances of the structures based on the additional input data input data for your package.

### [Add support for new types from supported packages](@id how_to-expand-supported_structs)

If you have defined new types of structures as subtypes of abstract types in the supported packages, _e.g._, new node or transmission mode descriptions, you will need to do the following:
- update the mapping corresponding to your new type. For instance, in the case of a new node, the correct mapping is `NODE_MAP`. The key will correspond to the string that will be given on the input data when you want to define an element of that type, while the value will be the type:

```julia
NODE_MAP["RefSource"] = RefSource
```

- redispatch over the function controlling the creation of the node, in our example `create_single_node`.
  The function creates an instance of the given type with the data contained in the input.
  Helper functions are used to convert the inputs to the constructor to the correct type.
  See [Auxiliary functions](@ref lib-pub-aux_funs). The function then returns the newly created instance.
  See the example for `RefSource`:

```julia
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
```

The following mapping dictionary and functions must be updated for umplementing new elements of the types:
- `Node`: `NODE_MAP`, `create_single_node`
- `Link`: `LINK_MAP`, `create_single_link`
- `ExtraData`: `EXTRADATA_MAP`, `create_single_extradata`
- `Area`: `AREA_MAP`, `create_single_area`
- `Transmission Mode`: `TRANSMODE_MAP`, `create_single_transmission_mode`
