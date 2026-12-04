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
inv_mode_fields
get_CAPEX
get_max_inst
get_initial_cap
get_lifetime
inv_type
```

### [Write methods](@id lib-int-EMIExt-ext-write)

```@docs
initial
add_investment_mode_fields!
```

## [EnergyModelsBase](@id lib-int-EMIExt-EMB)

### [Functions for accessing different information](@id lib-int-EMB-fun_field)

```@docs
get_elements_vec(system::EMInp.AbstractSystem)
```

## [EnergyModelsInputs](@id lib-int-EMIExt-EMInp)

### [Internal methods](@id lib-int-EMIExt-EMInp-int_met)

Functions for creating the `Case` type:

```@docs
EMInp.create_modeltype(type::Type{InvestmentModel}, dir_data::String, dir_dest::String, 𝒫::Vector{<:Resource}, 𝒯::TimeStructure, storyline::AbstractStoryline)
EMInp.create_single_data(data_type::Type{<:InvestmentData}, element_type, node_data::Dict, case_data::AbstractCaseData, modeltype::EnergyModel)
```

Functions for writing input files:

```@docs
EMInp.create_global_data_file(model::InvestmentModel, folder_default::String, misc::Dict)
EMInp.input_map(data::SingleInvData)
```
