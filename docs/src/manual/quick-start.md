# [Quick Start](@id man-quick)

## [Installation](@id man-quick-install)

> 1. Install the most recent version of [Julia](https://julialang.org/downloads/)
> 2. Install the package [`EnergyModelsBase`](https://energymodelsx.github.io/EnergyModelsBase.jl/) and the time package [`TimeStruct`](https://sintefore.github.io/TimeStruct.jl/), as you will need them to create your model, by running:
>
>    ```julia
>    ] add TimeStruct
>    ] add EnergyModelsBase
>    ```
>
> 3. Depending on your modelling needs you may want to install the package [`EnergyModelsInvestments`](https://energymodelsx.github.io/EnergyModelsInvestments.jl/) and/or the package [`EnergyModelsGeography`](https://energymodelsx.github.io/EnergyModelsGeography.jl/), by running:
>
>    ```julia
>    ] add EnergyModelsInvestments
>    ] add EnergyModelsGeography
>    ```
>
> 4. Install the package [`EnergyModelsInputs`](https://github.com/EnergyModelsX/EnergyModelsInputs.jl), by running:
>
>    ```julia
>    ] add EnergyModelsInputs
>    ```

## [Utilization](@id man-quick-utilize)

The utilization of `EnergyModelsInputs` is best learned by playing with the *[commented examples](https://github.com/EnergyModelsX/EnergyModelsInputs.jl/tree/main/examples)*.
The required files are described in the *[section File format](@ref man-format)* while the field names of the files are explained in the *[section Field reference](@ref fields-intro)*.

The key functions for utilizing `EnergyModelsInputs` are

1. [`setup_case`](@ref) if you only want to create the [`Case`](@extref EnergyModelsBase.Case) and
2. [`setup_case_model`](@ref) if you want to create the JuMP model as well.

These functions require as input the directory, the [`EnergyModel`](@extref EnergyModelsBase.EnergyModel) type, *e.g.*, [`OperationalModel`](@extref EnergyModelsBase.OperationalModel) for operational analyses or [`InvestmentModel`](@extref EnergyModelsBase.InvestmentModel) for investment analyses (requires loading `EnergyModelsInvestments`), the time structure and the [`AbstractInputCase`](@ref EMInp.AbstractInputCase).
The type of the latter is dependent on whether you want to use `EnergyModelsGeography` or not:

- [`BaseCase`](@ref) if you do not include `EnergyModelsGeography` or
- [`GeoBaseCase`](@ref) if you use `EnergyModelsGeography`.

!!! tip "Package loading"
    The functionality for other packages of `EnergyModelsX` is provided through package extensions.
    The extensions for `EnergyModelsGeography` and `EnergyModelsInvestments` are part of `EnergyModelsInputs`, while the other packages include an extension for `EnergyModelsInputs`, see *[Packages with an extension](@ref ext-gen-pkgs)*.
    An extension is only loaded if you load the individual package.

    As an example, if you want to utilize a geographical description, investments, and hydrogen technologies, you must load the respective packages through:

    ```julia
    using EnergyModelsBase
    using EnergyModelsGeography
    using EnergyModelsHydrogen
    using EnergyModelsInputs
    using EnergyModelsInvestments
    ```
