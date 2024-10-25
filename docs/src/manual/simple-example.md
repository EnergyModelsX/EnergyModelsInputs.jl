# [Examples](@id man-exampl)

## The package is installed with `] add`

From the Julia REPL, run

```julia
# Starts the Julia REPL
julia> using EnergyModelsInputs
# Get the path of the examples directory
julia> exdir = joinpath(pkgdir(EnergyModelsInputs), "examples")
# Include the code into the Julia REPL to run the examples
julia> include(joinpath(exdir, "example_EMB.jl"))
```
