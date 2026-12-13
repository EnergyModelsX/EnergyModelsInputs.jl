# EnergyModelsInputs

**EnergyModelsInputs** is a package to read the inputs and create the models from the [`EnergyModelsX`](https://github.com/EnergyModelsX) framework for energy system optimization models.
The package reads YAML and CSV files and automatically handles the creation of the model based on the information provided within the individual files.
The core package includes all descriptions from [`EnergyModelsBase`](https://energymodelsx.github.io/EnergyModelsBase.jl/stable/).
It can be used in combination with other packages from the same framework such as [`EnergyModelsGeography`](https://energymodelsx.github.io/EnergyModelsGeography.jl/) and [`EnergyModelsInvestments`](https://energymodelsx.github.io/EnergyModelsInvestments.jl/).

Other packages, *e.g.*, [`EnergyModelsCO2`](https://energymodelsx.github.io/EnergyModelsCO2.jl/stable/), [`EnergyModelsHeat`](https://energymodelsx.github.io/EnergyModelsHeat.jl/stable/), [`EnergyModelsHydrogen`](https://energymodelsx.github.io/EnergyModelsHydrogen.jl/stable/), [`EnergyModelsRecedingHorizon`](https://energymodelsx.github.io/EnergyModelsRecedingHorizon.jl/stable/), and [`EnergyModelsRenewableProducers`](https://energymodelsx.github.io/EnergyModelsRenewableProducers.jl/stable/), include an extension for `EnergyModelsInputs`.
They are listed in the section *[Packages with an extension](@ref ext-gen-pkgs)*.

The YAML files need to be structured as described in the section *[File format](@ref man-format)*.
The section *[Examples](@ref man-exampl)* explains how to run the provided examples.

## Manual outline

```@contents
Pages = [
    "manual/quick-start.md",
    "manual/philosophy.md",
    "manual/file_format.md",
    "manual/simple-example.md",
    "manual/NEWS.md",
]
Depth = 1
```

## Field reference outline

```@contents
Pages = [
    "fields/introduction.md",
    "fields/emb.md",
    "fields/emg.md",
    "fields/emi.md",
]
Depth = 1
```

## Extensions outline

```@contents
Pages = [
    "extensions/general.md",
]
Depth = 1
```

## How to guides

```@contents
Pages = [
    "how-to/create-input-files-from-case.md",
    "how-to/add-element-collection.md",
    "how-to/update-models.md",
]
Depth = 1
```

## Library outline

```@contents
Pages = [
    "library/public.md",
    "library/internals/types.md",
    "library/internals/functions-read.md",
    "library/internals/functions-elem_desc.md",
    "library/internals/functions-write.md",
    "library/internals/methods-fields.md",
    "library/internals/methods-EMB.md",
    "library/internals/methods-EMGExt.md",
    "library/internals/methods-EMIExt.md",
]
Depth = 1
```
