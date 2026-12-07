# [Public interface](@id lib-pub)

## [Module](@id lib-pub-module)

```@docs
EnergyModelsInputs
```

## [Storylines](@id lib-pub-storylines)

`Storylines` are used to define variations on the default case. It can be used for instance to implement different scenarios for costs or for studying various energy system compositions.
The package exports the types `BaseStoryline` and `Storyline` but it is possible to create a specific storyline as a subtype of `AbstractStoryline` to make more systematic changes, for instance doubling the cost of all storages.
Note that these changes are currently experimental.

```@docs
AbstractStoryline
BaseStoryline
Storyline
```

## [Cases](@id lib-pub-cases)

Similarly to `Storylines`, `Cases` can also be used for redispatching functions, in particular for implementing sensitivity analysis.
There is a distinction between case with the [`EnergyModelsGeography`](@extref EnergyModelsGeography EnergyModelsGeography) package (`AbstractGeoInputCase`) and without (`AbstractInputCase`). It is important to use the correct type of case depending on whether you use the [`EnergyModelsGeography`](@extref EnergyModelsGeography EnergyModelsGeography) package or not.

```@docs
BaseCase
GeoBaseCase
```

## [Main function](@id lib-pub-main_fun)

The main functions to be aware of for using this package are `setup_case` and `setup_case_model`.
They are used to read the input data files and setup the case and model.
The difference between both functions is that `setup_case` does not create the `JuMP` model while `setup_case_model` provides you with a `JuMP` model.

The function requires certain things to be defined *a priori*:

- a timestructure for the model,
- a case as described in *[Section Cases](@ref lib-pub-cases)*,
- a root datafolder where the input files can be found, and
- the type of model to be run.

Optionally, you can also pass a `Storyline`.

```@docs
setup_case
setup_case_model
```

## [Create input files](@id lib-pub-create_input_files)

A convenient function to be aware of using this package is `create_input_files`, which creates the input files in the format of this package based on a `case` variable.

```@docs
create_input_files
```

## [Auxiliary functions](@id lib-pub-aux_funs)

Certain helper functions are exported as they can be useful when implementing extensions in other packages for input data reading.
It is not required to provide new methods to these functions.

```@docs
time_profile
resource_dict
match_resource
match_node
create_data
get_stor_params
data_path
```
