# [Extend to work with other packagess](@id ext-gen)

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
    node_type::Type{RefSource},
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
    return RefSource(
        id,
        time_profile(node_data["capacity"], 𝒯),
        time_profile(node_data["OPEX_variable"], 𝒯),
        time_profile(node_data["OPEX_fixed"], 𝒯),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
end
```

## [Summary](@id ext-gen-new_pkg-sum)

The following mapping dictionary and functions must be updated for implementing new elements:

| Type  | Map   | Function |
|:------|:------|:---------|
| `Node`    | `NODE_MAP`    | [`create_single_node`](@ref EnergyModelsInputs.create_single_node)  |
| `Link`    | `LINK_MAP`    | [`create_single_link`](@ref EnergyModelsInputs.create_single_link)  |
| `Data`    | `EXTRADATA_MAP`    | [`create_single_data`](@ref EnergyModelsInputs.create_single_data)  |
| `Area`    | `AREA_MAP`    | [`create_single_area`](@ref EMGExt.create_single_area)  |
| `Transmission Mode`   | `TRANSMODE_MAP`   | [`create_single_transmission_mode`](@ref EMGExt.create_single_transmission_mode) |

Note that the mapping dictionary is declared within `EnergyModelsInputs`.
You must hence use, *e.g.*, `EnergyModelsInputs.NODE_MAP` when you plan to add a new type or when creating a new method for `create_single_node`.
