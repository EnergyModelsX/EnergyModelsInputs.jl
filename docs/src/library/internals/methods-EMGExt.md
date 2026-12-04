# [`EnergyModelsGeography` extension](@id lib-int-EMGExt)

## [Index](@id lib-int-EMGExt-idx)

```@index
Pages = ["methods-EMGExt.md"]
```

```@meta
CurrentModule =
    Base.get_extension(EnergyModelsInputs, :EMGExt)
```

## [Extension](@id lib-int-EMGExt-ext)

### [Extension methods](@id lib-int-EMGExt-ext-ext)

For each individual type, you can provide new methods for the following functions:

```@docs
create_single_area
create_single_transmission_mode
```

### [Utility methods](@id lib-int-EMGExt-ext-util)

```@docs
match_area
match_mode
haversine
get_distance_factor
update_values!
get_inlet_resources
get_outlet_resources
```

## [EnergyModelsInputs](@id lib-int-EMGExt-EMInp)

### [Types](@id lib-int-EMGExt-EMInp-typ)

The following types are introduced for simplifying the internal calculations.

```@docs
AreaTransDesc
```

### [Internal methods](@id lib-int-EMGExt-EMInp-int_met)

Functions for creating the `Case` type:

```@docs
EMInp.create_element_desc(desc_type::Type{AreaTransDesc}, data::Dict, casetype::EMInp.AbstractInputCase, storyline::AbstractStoryline)
EMInp.is_valid(::Type{AreaTransDesc}, ::EMInp.AbstractInputCase)
EMInp.element_order(::Type{AreaTransDesc})
EMInp.create_elements(desc::AreaTransDesc, 𝒳ᵛᵉᶜ::Vector{Vector}, casedata::EMInp.AbstractCaseData, modeltype::EnergyModel)
EMInp.create_availability_links(prefix::String, casedata::EMInp.AbstractCaseData, parent::AreaTransDesc, 𝒩::Vector{<:EMB.Node}, 𝒩ᵃᵛ::Vector{<:EMB.Node}, 𝒫ᵈⁱʳ::Vector{<:Resource})
EMInp._warn_type(::Type{GeoAvailability}, ::Type{GenAvailability}, ::Any)
```

Functions for the areas as elements of future values:

```@docs
EMInp.element_type_map(::Type{<:Area})
EMInp.element_accessor(::Type{<:Area})
```

Functions for writing input files:

```@docs
EMInp.input_map(area::Area)
EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::LimitedExchangeArea)
EMInp._to_dict(::EMInp.SystemGeo, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
EMInp.input_map(mode::TransmissionMode)
EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::PipeLinepackSimple)
EMInp._to_dict(node::Area, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
EMInp.is_written(::Area)
```

## [EnergyModelsGeography](@id lib-int-EMGExt-EMG)

### [Functions for accessing fields](@id lib-int-EMGExt-EMG-fun_field)

The following functions are introduced for [`AreaTransDesc`](@ref) and `ElementCaseDesc` types and [`CaseData`](@ref EMInp.CaseData):

```@docs
EMG.get_areas
EMG.get_transmissions
```
