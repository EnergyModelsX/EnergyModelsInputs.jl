# [Add element collections](@id how_to-add_elem_coll)

A case file consists of top-level collections, *e.g.*, `techs` and `links` or `areas` and `transmissions`.
Each collection is read by an element description, a subtype of [`AbstractElementDesc`](@ref EnergyModelsInputs.AbstractElementDesc).
An element description creates one or several vectors of [`AbstractElement`](@extref EnergyModelsBase.AbstractElement)s and their couplings within the [`Case`](@extref EnergyModelsBase.Case).

If your package introduces a new [`AbstractElement`](@extref EnergyModelsBase.AbstractElement), you can read its instances from a new collection in the case file through a new element description.
Neither a new case description nor a new method for the function [`create_case`](@ref EnergyModelsInputs.create_case) is required.
The new collection is combined automatically with all other collections.

!!! note "Writing input files"
    Element descriptions only cover reading the input files.
    The function [`create_input_files`](@ref) does not write the elements of new collections and warns about them.

`EnergyModelsInputs` and its extensions include the following element descriptions:

| Element description | Keys | Created elements | Package |
| :--- | :--- | :--- | :--- |
| [`NodeLinkDesc`](@ref EnergyModelsInputs.NodeLinkDesc) | `techs`, `links` | `Node`, `Link` | `EnergyModelsInputs` |
| [`AreaTransDesc`](@ref EMGExt.AreaTransDesc) | `areas`, `transmissions` | `Node`, `Link`, `Area`, `Transmission` | `EnergyModelsGeography` extension |
| [`FutureValueDesc`](@ref EMRHExt.FutureValueDesc) | `future_values` | `FutureValue` | `EnergyModelsRecedingHorizon` extension |

The following sections use the example of a new element `Market` that is read from the collection `markets` and connected to a node.
The functions `Market` and `get_markets` are assumed to be defined in your package as described in *[Create a new element](@extref EnergyModelsBase how_to-create_element)*.

The individual steps are given as:

1. Create a subtype of [`AbstractElementDesc`](@ref EnergyModelsInputs.AbstractElementDesc).
2. Register the keys of the collection in `ELEMENTDESC_MAP` within the function `__init__` of your extension.
3. Add a method to the function [`create_element_desc`](@ref EnergyModelsInputs.create_element_desc).
4. Add a method to the function [`create_elements`](@ref EnergyModelsInputs.create_elements).
5. Add methods to the functions [`requires`](@ref EnergyModelsInputs.requires), [`element_order`](@ref EnergyModelsInputs.element_order), and [`is_valid`](@ref EnergyModelsInputs.is_valid), if required.
6. Document the fields of the collection as described in *[Document the fields](@ref ext-gen-new_pkg-doc)*.
7. Test the creation of a case including the new collection.

## [1. Create the element description type](@id how_to-add_elem_coll-type)

The element description type stores the data of the collection as read from the case file:

```julia
struct MarketDesc <: EnergyModelsInputs.AbstractElementDesc
    markets::Dict
end
```

## [2. Register the collection](@id how_to-add_elem_coll-map)

The key of the collection in the case file is registered in the mapping `ELEMENTDESC_MAP` within the function `__init__` of your extension:

```julia
function __init__()
    EnergyModelsInputs.ELEMENTDESC_MAP["markets"] = MarketDesc
end
```

You can register several keys for the same element description, as done for `techs` and `links`.
The element description is then created once and can read all its keys.

!!! warning "Keys of collections"
    A key must not be the prefix of another key in `ELEMENTDESC_MAP`.
    The sub files of a case folder are assigned to the collections through their prefix, as described in the section *[File format](@ref man-format)*.

## [3. Create the element description](@id how_to-add_elem_coll-desc)

You must add a method to the function [`create_element_desc`](@ref EnergyModelsInputs.create_element_desc) for your element description type.
The function receives the complete merged case file, so that an element description can combine several collections:

```julia
EnergyModelsInputs.create_element_desc(
    desc_type::Type{MarketDesc},
    data::Dict,
    casetype::EnergyModelsInputs.AbstractInputCase,
    storyline::AbstractStoryline,
) = MarketDesc(copy(data["markets"]))
```

The arguments `casetype` and `storyline` allow you to create the element description differently for a given case or storyline.

## [4. Create the elements](@id how_to-add_elem_coll-elem)

You must add a method to the function [`create_elements`](@ref EnergyModelsInputs.create_elements) for your element description.
The function returns the vector of the new element vectors and the vector of their couplings.
The argument `𝒳ᵛᵉᶜ` includes all element vectors that were created before, so that you can, *e.g.*, extract the nodes through the function `get_nodes`:

```julia
function EnergyModelsInputs.create_elements(
    desc::MarketDesc,
    𝒳ᵛᵉᶜ::Vector{Vector},
    casedata::EnergyModelsInputs.AbstractCaseData,
    modeltype::EnergyModel,
)
    # Extract the nodes, the time structure, and the data path
    𝒩 = get_nodes(𝒳ᵛᵉᶜ)
    𝒯 = get_time_struct(casedata)
    dir_data = data_path(casedata)

    # Create the markets
    ℳ = Market[
        Market(
            id,
            EnergyModelsInputs.match_node(market_data["node"], 𝒩),
            time_profile(market_data["price"], 𝒯, dir_data),
        ) for (id, market_data) ∈ desc.markets
    ]
    return Vector[ℳ], Vector{Function}[[get_markets, get_nodes]]
end
```

!!! warning "Element types"
    Two element descriptions must not create vectors of the same `AbstractElement` supertype.
    [`create_case`](@ref EnergyModelsInputs.create_case) throws an error in this case.

## [5. Optional functions](@id how_to-add_elem_coll-opt)

The following functions have default methods and only require a new method if the default is not suitable:

- [`requires`](@ref EnergyModelsInputs.requires) returns the `AbstractElement` types that must be created before your elements.
  The default is an empty tuple.
  In the example, the markets require nodes:

  ```julia
  EnergyModelsInputs.requires(::Type{MarketDesc}) = (EMB.Node,)
  ```

  The requirement is satisfied independently of the element description creating the nodes, *e.g.*, through `techs` or within `areas`.
  [`create_case`](@ref EnergyModelsInputs.create_case) throws an error if no element description creates a required type.
- [`element_order`](@ref EnergyModelsInputs.element_order) returns the position of the elements within the [`Case`](@extref EnergyModelsBase.Case).
  The default is 100, placing the elements after the nodes, links, areas, and transmission corridors (10) and the future values (30).
- [`is_valid`](@ref EnergyModelsInputs.is_valid) returns whether the collection can be used in a given input case.
  The default is `true`.
  An [`AreaTransDesc`](@ref EMGExt.AreaTransDesc) is, *e.g.*, only valid for an [`AbstractGeoInputCase`](@ref EnergyModelsInputs.AbstractGeoInputCase), while a [`NodeLinkDesc`](@ref EnergyModelsInputs.NodeLinkDesc) is invalid for it.

## [Future values of the new elements](@id how_to-add_elem_coll-fv)

Future values select their elements through the field `element`, as described in the Section *[Future value types](@ref fields-emrh-fv)*.
The value of the field is mapped to an `AbstractElement` supertype through the mapping `ELEMENT_MAP`.
If future values should be able to use your new elements, you must

1. register the supertype in `ELEMENT_MAP` within the function `__init__` of your extension,
2. add a method to the function [`element_accessor`](@ref EnergyModelsInputs.element_accessor) returning the function for extracting the elements from a `Case`, and
3. add a method to the function [`element_type_map`](@ref EnergyModelsInputs.element_type_map) returning the mapping of the type strings of your elements, if your package has such a mapping.

```julia
function __init__()
    EnergyModelsInputs.ELEMENTDESC_MAP["markets"] = MarketDesc
    EnergyModelsInputs.ELEMENT_MAP["Market"] = Market
end

EnergyModelsInputs.element_accessor(::Type{<:Market}) = get_markets
```

Future values only receive the elements created before them.
The function [`element_order`](@ref EnergyModelsInputs.element_order) must hence return a value lower than 30 for your element description:

```julia
EnergyModelsInputs.element_order(::Type{MarketDesc}) = 20
```

!!! note "Supported elements"
    The future value types `TypeFutureValue` and `StorageValueCuts` of `EnergyModelsRecedingHorizon` only support nodes and throw an error for other elements.
    New elements can hence only be used by new future value types with a method for the function [`create_single_future_value`](@ref EMRHExt.create_single_future_value).
