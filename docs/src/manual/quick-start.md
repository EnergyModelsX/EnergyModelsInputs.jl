# [Quick Start](@id man-quick)

> 1. Install the most recent version of [Julia](https://julialang.org/downloads/)
> 2. Install the package [`EnergyModelsBase`](https://energymodelsx.github.io/EnergyModelsBase.jl/) and the time package [`TimeStruct`](https://sintefore.github.io/TimeStruct.jl/), as you will need them to create your model, by running:
>
>    ```julia
>    ] add TimeStruct
>    ] add EnergyModelsBase
>    ```
> 3. Depending on your modelling needs you may want to install the package [`EnergyModelsInvestments`](https://energymodelsx.github.io/EnergyModelsInvestments.jl/) and the package [`EnergyModelsGeography`](https://energymodelsx.github.io/EnergyModelsGeography.jl/), by running:
>
>    ```julia
>    ] add EnergyModelsInvestments
>    ] add EnergyModelsGeography
>    ```
> 4. Install the package [`EnergyModelsInputs`](https://energymodelsx.github.io/EnergyModelsInputs.jl/), by running:
>
>    ```julia
>    ] add EnergyModelsInputs
>    ```

!!! note
    If you receive the error that `EnergyModelsInputs` is not yet registered, you have to add the package using the GitHub repositories through
    ```
    ] add https://github.com/EnergyModelsX/EnergyModelsInputs.jl
    ```
    Once the package is registered, this is not required.
