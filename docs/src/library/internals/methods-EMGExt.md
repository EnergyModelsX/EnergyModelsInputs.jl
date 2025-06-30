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

The following functions are incoporated for adding all instances for a given type:

```@docs
create_areas_nodes_links
create_transmissions
```

For each individual type, you can provide new methods for the following functions:

```@docs
create_single_area
create_single_transmission_mode
```

### [Utility methods](@id lib-int-EMGExt-ext-util)

```@docs
match_area
match_mode
get_distance_factor
update_values!
```

## [EnergyModelsInputs](@id lib-int-EMGExt-EMInp)

### [Types](@id lib-int-EMGExt-EMInp-typ)

The following type is introduced for simplifying the the internal calculations.

```@docs
GeoCaseDesc
```

### [Internal methods](@id lib-int-EMGExt-EMInp-int_met)

Functions for creating the `Case` type:

```@docs
INP.create_casedesc(data::Dict, casetype::INP.AbstractGeoInputCase, storyline::AbstractStoryline)
INP.create_case(modeltype::EnergyModel, case_data::CaseData{GeoCaseDesc})
INP.create_nodes(area_id, case_data::CaseData{GeoCaseDesc}, case_desc::AbstractCaseDesc, modeltype::EnergyModel)
```

Functions for writing input files:

```@docs
INP.input_map(area::Area)
INP.add_additional_fields!(map::OrderedDict{String,Any}, ::LimitedExchangeArea)
INP._to_dict(::INP.SystemGeo, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
INP.input_map(mode::TransmissionMode)
INP.add_additional_fields!(map::OrderedDict{String,Any}, ::PipeLinepackSimple)
INP._to_dict(node::Area, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
```

## [EnergyModelsGeography](@id lib-int-EMGExt-EMG)

### [Functions for accessing fields](@id lib-int-EMGExt-EMG-fun_field)

The following functions are introduced for [`GeoCaseDesc`](@ref) types and [`CaseData`](@ref):

```@docs
EMG.get_areas
EMG.get_transmissions
```
