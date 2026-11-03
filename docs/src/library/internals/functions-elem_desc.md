# [Internal functions - Element descriptions](@id lib-int-fun-elem_desc)

## [Index](@id lib-int-fun-elem_desc-idx)

```@index
Pages = ["functions-elem_desc.md"]
```

```@meta
CurrentModule = EnergyModelsInputs
```

## [Interface functions](@id lib-int-fun-elem_desc-interface)

The following functions must or can be extended when introducing a new [`AbstractElementDesc`](@ref), see *[Add element collections](@ref how_to-add_elem_coll)*:

```@docs
create_element_desc(desc_type::Type{NodeLinkDesc}, data::Dict, casetype::AbstractInputCase, storyline::AbstractStoryline)
create_elements(desc::NodeLinkDesc, 𝒳ᵛᵉᶜ::Vector{Vector}, casedata::AbstractCaseData, modeltype::EnergyModel)
requires(::Type{<:AbstractElementDesc})
is_valid(::Type{<:AbstractElementDesc}, ::AbstractInputCase)
element_order(::Type{<:AbstractElementDesc})
```

## [Element functions](@id lib-int-fun-elem_desc-elem)

The following functions must be extended when registering a new `AbstractElement` supertype in `ELEMENT_MAP`, see *[Future values of the new elements](@ref how_to-add_elem_coll-fv)*:

```@docs
element_type_map(::Type{<:EMB.Node})
element_accessor(::Type{<:EMB.Node})
```

## [Accessor functions](@id lib-int-fun-elem_desc-access)

```@docs
get_element_desc
```
