# [`EnergyModelsInvestments` extension](@id lib-int-EMIExt)

## [Index](@id lib-int-EMIExt-idx)

```@index
Pages = ["methods-EMIExt.md"]
```

```@meta
CurrentModule =
    Base.get_extension(EnergyModelsInputs, :EMIExt)
```

## [Extension](@id lib-int-EMIExt-ext)

### [Core methods](@id lib-int-EMIExt-ext-core)

```@docs
get_inv_data
```

### [Utility methods](@id lib-int-EMIExt-ext-util)

The following functions are created for allowing for differing investment data descriptions:

```@docs
get_field
get_lifetime_mode
get_inv_mode
get_CAPEX
get_max_inst
get_initial_cap
get_lifetime
inv_type
```

## [EnergyModelsInputs](@id lib-int-EMIExt-EMInp)

### [Internal methods](@id lib-int-EMIExt-EMInp-int_met)

```@docs
INP.create_modeltype(type::Type{InvestmentModel}, folder::String, 𝒫::Vector{<:Resource}, 𝒯::TimeStructure, storyline::AbstractStoryline)
INP.create_single_data(data_type::Type{<:InvestmentData}, element_type, node_data::Dict, case_data::AbstractCaseData, modeltype::EnergyModel)
```
