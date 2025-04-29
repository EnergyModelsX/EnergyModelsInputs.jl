# [Extend to work with other packages`](@id ext-gen)

This package implements the necessary classes for the packages `EnergyModelsBase`, `EnergyModelsGeography`, and `EnergyModelsInvestments`.
To use this package with other packages, it is necessary to add an extension to your package including:

- a mapping dictionary, making the link between the strings used in the input file and the types defined by your package and
- the necessary functions to create the instances of the structures based on the additional input data for your package.

!!! note "Current status"
    Extentions should be located in the package that wishes to be compatible with `EnergyModelsInputs`.
    However, before the package is registered and made open externally, the support of some additional package is temporarily implemented here.

## [Add the types to the mapping](@id ext-gen-new_pkg-map)

You will first have to  update the mapping corresponding to your new type.
For instance, in the case of a new node, the correct mapping is `NODE_MAP`.
The key will correspond to the string that will be given on the input data when you want to define an element of that type, while the value will be the type:

```julia
NODE_MAP["RefSource"] = RefSource
```

It is not necessary that the key equals the type.
It can be however beneficial.

## [Add a function for your new type](@id ext-gen-new_pkg-fun)

You have to add a new method to an existing function within `EnergyModelsInputs`.
The relevant function controls the creation of the type, in our example for a node the function `create_single_node`.
The function creates an instance of the given type with the data contained in the input.
Helper functions are used to convert the inputs to the constructor to the correct type.
See *[Auxiliary functions](@ref lib-pub-aux_funs)*.
The function then returns the newly created instance.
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
        time_profile(node["capacity"], get_time_struct(casedata)),
        time_profile(node["OPEX_variable"], get_time_struct(casedata)),
        time_profile(node["OPEX_fixed"], get_time_struct(casedata)),
        resource_dict(Dict(node["output"]), get_products(casedata)),
        create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
```

## [Summary](@id ext-gen-new_pkg-sum)

The following mapping dictionary and functions must be updated for implementing new elements:

| Type  | Map   | Function |
|:------|:------|:---------|
| `Node`    | `NODE_MAP`    | [`create_single_node`](@ref EnergyModelsInputs.create_single_node)  |
| `Link`    | `LINK_MAP`    | [`create_single_link`](@ref EnergyModelsInputs.create_single_link)  |
| `Data`    | `EXTRADATA_MAP`    | [`create_single_extradata`](@ref EnergyModelsInputs.create_single_extradata)  |
| `Area`    | `AREA_MAP`    | `create_single_area`  |
| `Transmission Mode`   | `TRANSMODE_MAP`   | `create_single_transmission_mode` |
