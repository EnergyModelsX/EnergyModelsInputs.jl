# [`EnergyModelsRecedingHorizon` extension](@id lib-int-EMRHExt)

## [Index](@id lib-int-EMRHExt-idx)

```@index
Pages = ["methods-EMRHExt.md"]
```

## [Extension](@id lib-int-EMRHExt-ext)

### [Extension methods](@id lib-int-EMRHExt-ext-ext)

The following functions are incorporated for adding all instances for a given type:

```@docs
EMRHExt.create_future_values
```

For each individual type, you can provide new methods for the following functions:

```@docs
EMRHExt.create_single_future_value
```

### [Utility methods](@id lib-int-EMRHExt-ext-util)

The following function creates the cuts of [`StorageValueCuts`](@extref EnergyModelsRecedingHorizon.StorageValueCuts):

```@docs
EMRHExt.create_stor_val_cuts
```

The following function extracts the elements of a future value:

```@docs
EMRHExt.get_fv_elements
```

## [EnergyModelsInputs](@id lib-int-EMRHExt-EMInp)

### [Types](@id lib-int-EMRHExt-EMInp-typ)

The following type is introduced for simplifying the internal calculations:

```@docs
EMRHExt.FutureValueDesc
```

### [Internal methods](@id lib-int-EMRHExt-EMInp-int_met)

Functions for creating the `Case` type:

```@docs
EMInp.create_element_desc(desc_type::Type{EMRHExt.FutureValueDesc}, data::Dict, casetype::EMInp.AbstractInputCase, storyline::EMInp.AbstractStoryline)
EMInp.requires(::Type{EMRHExt.FutureValueDesc})
EMInp.element_order(::Type{EMRHExt.FutureValueDesc})
EMInp.create_elements(desc::EMRHExt.FutureValueDesc, 𝒳ᵛᵉᶜ::Vector{Vector}, casedata::EMInp.AbstractCaseData, modeltype::EnergyModel)
```

Functions for writing input files:

```@docs
EMInp.create_input_files(case::Case, modeltype::RecHorOperationalModel, folder::String)
```

## [EnergyModelsRecedingHorizon](@id lib-int-EMRHExt-EMRH)

### [Functions for accessing fields](@id lib-int-EMRHExt-EMRH-fun_field)

The following functions are introduced for [`FutureValueDesc`](@ref EMRHExt.FutureValueDesc) and `ElementCaseDesc` types:

```@docs
EMRH.get_future_value
```
