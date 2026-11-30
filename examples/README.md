# Running the examples

You have to add the package `EnergyModelsInputs` to your current project in order to run the examples.
It is not necessary to add the other used packages, as the example is instantiating itself.
How to add packages is explained in the *[Quick start](https://energymodelsx.github.io/EnergyModelsInputs.jl/stable/manual/quick-start/)* of the documentation.

You can run from the Julia REPL the following code:

```julia
# Import EnergyModelsInputs
using EnergyModelsInputs

# Get the path of the examples directory
exdir = joinpath(pkgdir(EnergyModelsInputs), "examples")

# Include the code into the Julia REPL to run the simple example
include(joinpath(exdir, "example_EMB.jl"))
```
