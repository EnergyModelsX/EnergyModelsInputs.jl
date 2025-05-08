# [Quick Start](@id man-quick)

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
> 4. Install the package [`EnergyModelsInputs`](https://gitlab.sintef.no/clean_export/energymodelsinputs.jl), by running:
>
>    ```julia
>    ] add EnergyModelsInputs
>    ```
>
>    This requires that you have added the *[internal registry](https://gitlab.sintef.no/clean_export/registrycleanexport)*.
>    If this is not the case, you need to manually clone the package an and add it locally to your environment.
