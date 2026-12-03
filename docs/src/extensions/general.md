# [Extend to work with other packages](@id ext-gen)

This package implements the necessary classes for the packages `EnergyModelsBase`, `EnergyModelsGeography`, and `EnergyModelsInvestments`.
To use this package with other packages, it is necessary to add an extension to your package including:

- a mapping dictionary, making the link between the strings used in the input file and the types defined by your package and
- the necessary functions to create the instances of the structures based on the additional input data for your package.

## [Packages with an extension](@id ext-gen-pkgs)

The following packages include an extension for `EnergyModelsInputs`.
The fields of their types are described in the documentation of the respective package:

| Package | Input documentation |
| :--- | :--- |
| `EnergyModelsCO2` | *[Use input files](https://energymodelsx.github.io/EnergyModelsCO2.jl/stable/how-to/use_input_files/)* |
| `EnergyModelsFlex` | *[Use input files](https://energymodelsx.github.io/EnergyModelsFlex.jl/stable/how-to/use_input_files/)* |
| `EnergyModelsHeat` | *[Use input files](https://energymodelsx.github.io/EnergyModelsHeat.jl/stable/howto/use_input_files/)* |
| `EnergyModelsHydrogen` | *[Use input files](https://energymodelsx.github.io/EnergyModelsHydrogen.jl/stable/how-to/use_input_files/)* |
| `EnergyModelsLanguageInterfaces` | *[Use input files](https://energymodelsx.github.io/EnergyModelsLanguageInterfaces.jl/stable/how-to/use_input_files/)* |
| `EnergyModelsRecedingHorizon` | *[Use input files](https://energymodelsx.github.io/EnergyModelsRecedingHorizon.jl/stable/how-to/use_input_files/)* |
| `EnergyModelsRenewableProducers` | *[Use input files](https://energymodelsx.github.io/EnergyModelsRenewableProducers.jl/stable/how-to/use_input_files/)* |

The extension of a package is loaded if both the package and `EnergyModelsInputs` are loaded.
You can access it through, *e.g.*, `Base.get_extension(EnergyModelsCO2, :EMInpExt)`.

## [Create the extension](@id ext-gen-new_pkg-ext)

The extension is located in the package that it supports, in the folder `ext/EMInpExt`.
`EnergyModelsInputs` is a weak dependency of this package, declared in its `Project.toml`:

```toml
[weakdeps]
EnergyModelsInputs = "f190300a-855a-48ab-be64-39eb4dc6a2a2"

[extensions]
EMInpExt = "EnergyModelsInputs"

[compat]
EnergyModelsInputs = "0.9"
```

The module of the extension loads the required packages and registers all types in the function `__init__`:

```julia
module EMInpExt

using EnergyModelsBase
using EnergyModelsInputs
using EnergyModelsInputs.OrderedCollections: OrderedDict
using MyPackage
using TimeStruct

const EMB = EnergyModelsBase
const EMInp = EnergyModelsInputs

include(joinpath("add_functions", "node.jl"))
include(joinpath("create_input_functions", "node.jl"))

function __init__()
    EMInp.NODE_MAP["MyNode"] = MyNode
end

end
```

The files follow the layout of `EnergyModelsInputs`: the methods for reading are in the folder `add_functions` and the methods for writing in the folder `create_input_functions`, with one file per kind of element, *e.g.*, `node.jl` or `link.jl`.

`OrderedDict` is required for writing input files.
It is imported through `EnergyModelsInputs`, so that your package does not require `OrderedCollections` as a dependency.

## [Add the types to the mapping](@id ext-gen-new_pkg-map)

You will first have to update the mapping corresponding to your new type.
For instance, in the case of a new node, the correct mapping is `NODE_MAP`.
The key will correspond to the string that will be given on the input data when you want to define an element of that type, while the value will be the type:

```julia
NODE_MAP["RefSource"] = RefSource
```

It is not necessary that the key equals the type.
It can be however beneficial.

## [Add a function for your new type](@id ext-gen-new_pkg-fun)

You have to add a new method to an existing function within `EnergyModelsInputs`.
The relevant function controls the creation of the type, in our example for a node the function `create_single_node`.
The function creates an instance of the given type with the data contained in the input.
Helper functions are used to convert the inputs to the constructor to the correct type.
See *[Auxiliary functions](@ref lib-pub-aux_funs)*.
The function then returns the newly created instance.
See the example for `RefSource`:

```julia
function create_single_node(
    node_type::Type{RefSource},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the node
    return RefSource(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        resource_dict(Dict(node_data["output"]), 𝒫),
        create_data(node_type, node_data, case_data, modeltype),
    )
end
```

A new subtype of `Availability`, `Source`, `NetworkNode`, `Storage`, or `Sink` with other fields than the corresponding reference type (`GenAvailability`, `RefSource`, `RefNetworkNode`, `RefStorage`, or `RefSink`) requires its own method.
The methods for these abstract types create the node with the fields of the reference type and warn if they are called for another type.
A subtype of `Storage` requires its own method as well if the storage behavior is not its only type parameter, as the method for `Storage` creates the node with the behavior as single type parameter.
A type with exactly the fields of the reference type requires no method.
It is sufficient to register it in `NODE_MAP` and to suppress the warning through a method for the function [`_warn_type`](@ref EnergyModelsInputs._warn_type):

```julia
EMInp._warn_type(::Type{MyNode}, ::Type{RefNetworkNode}, ::Any) = nothing
```

The argument `storyline` allows you to create a type differently for a given storyline.
In this case, you add a method that dispatches in addition on the storyline type, *e.g.*, `storyline::Storyline`.

## [Summary](@id ext-gen-new_pkg-sum)

The following mapping dictionary and functions must be updated for implementing new elements:

| Type | Map | Function |
| :--- | :--- | :--- |
| `Resource` | `RESOURCE_MAP` | [`create_single_resource`](@ref EnergyModelsInputs.create_single_resource) |
| `Node` | `NODE_MAP` | [`create_single_node`](@ref EnergyModelsInputs.create_single_node) |
| `Link` | `LINK_MAP` | [`create_single_link`](@ref EnergyModelsInputs.create_single_link) |
| `Formulation` | `LINK_MAP` | - |
| `ExtensionData` | `EXTDATA_MAP` | [`create_single_data`](@ref EnergyModelsInputs.create_single_data) |
| `EmissionsData` | `EMISSIONSDATA_MAP` | [`create_emission_data`](@ref EnergyModelsInputs.create_emission_data) |
| `StorageBehavior` | `STORAGEBEHAVIOR_MAP` | - |
| `AbstractStorageParameters` | `STORAGEPARAMETERS_MAP` | [`get_stor_params`](@ref EnergyModelsInputs.get_stor_params) |
| `Area` | `AREA_MAP` | [`create_single_area`](@ref EMGExt.create_single_area) |
| `TransmissionMode` | `TRANSMODE_MAP` | [`create_single_transmission_mode`](@ref EMGExt.create_single_transmission_mode) |

Link formulations and storage behaviors do not have fields.
They only require the entry in the mapping.

If your package introduces a new `AbstractElement` with its own collection in the case file, see *[Add element collections](@ref how_to-add_elem_coll)*.

If your types require the selection between several subtypes of a field, *e.g.*, different types of load limits of a node, you can declare your own mapping in your extension.

For `TransmissionMode`s, you must furthermore create new methods for the functions [`get_inlet_resources`](@ref EMGExt.get_inlet_resources) and [`get_outlet_resources`](@ref EMGExt.get_outlet_resources) if you use different names than specified for the subtypes of `PipeMode` and `TransmissionMode`, see the *[description of `EnergyModelsGeography`](@ref fields-emg)*.

Note that the mapping dictionary is declared within `EnergyModelsInputs`.
You must hence use, *e.g.*, `EnergyModelsInputs.NODE_MAP` when you plan to add a new type or when creating a new method for `create_single_node`.

Both `AREA_MAP` and `TRANSMODE_MAP` are declared within the extension.
You can access them through:

```julia
const EMGExt = Base.get_extension(EnergyModelsInputs, :EMGExt)
EMGExt.AREA_MAP # To access the area map
EMGExt.TRANSMODE_MAP # To access the transmission mode map
```

if the extension is loaded.

## [Write input files](@id ext-gen-new_pkg-write)

The function [`create_input_files`](@ref) is only kept for backwards compatibility and should not be used for new developments.
If you still require it for your types, you have to add a method to the function [`input_map`](@ref EnergyModelsInputs.input_map) or [`add_additional_fields!`](@ref EnergyModelsInputs.add_additional_fields!), as described in *[Create input files from case](@ref how_to-create_inp_files-custom)*.

## [Document the fields](@id ext-gen-new_pkg-doc)

You should document the fields of your types in the format described in the Section *[Table format](@ref fields-shared-format)* of the introduction to the field reference.
Additional kinds and mappings are explained in a separate section of your documentation page.

## [Test the extension](@id ext-gen-new_pkg-test)

The constructor `CaseData(𝒯, 𝒫, modeltype)` of [`CaseData`](@ref EnergyModelsInputs.CaseData) creates the case data that the functions for creating your types require.
It allows testing these functions without input files:

```julia
case_data = EMInp.CaseData(𝒯, 𝒫, modeltype)
node_data = Dict(
    "type" => "MyNode",
    "capacity" => 10,
    "OPEX_variable" => 2,
    "OPEX_fixed" => 1,
    "input" => Dict("Power" => 1),
    "output" => Dict("Heat" => 0.9),
)
node_type = EMInp.NODE_MAP[node_data["type"]]
n = EMInp.create_single_node(
    node_type,
    "my_node",
    node_data,
    case_data,
    BaseStoryline(),
    modeltype,
)
```

The keyword arguments `data_path`, `case`, and `storyline` of the constructor set the corresponding fields, *e.g.*, the folder of CSV files.

## [Checklist](@id ext-gen-new_pkg-check)

1. Add `EnergyModelsInputs` as weak dependency and create the extension `EMInpExt` in your package.
2. Register your types in the mappings within the function `__init__` of your extension.
3. Add the methods for creating your types.
4. Document the fields of your types.
5. Test the creation of your types and of a case including them.
