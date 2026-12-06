# [Introduction](@id fields-intro)

This section lists the fields of the YAML input files for each element type.
The fields are grouped by the package introducing the element type.
Each element type is described through a table with the same three columns.
A link to the documentation of the respective package is provided on each page for further details on the modelling of the element.
The fields of the types of other packages are described in the documentation of the respective package, see *[Packages with an extension](@ref ext-gen-pkgs)*.

This page explains the layout of the field tables, the vocabulary used for the kind of a value, and the field groups that are shared by several element types.
Every element table repeats the rows of the shared groups it uses.
It is hence not necessary to jump to this page when reading an element table.
The shared groups provide the additional details, *e.g.*, which combination of fields is required for a given parameter type.

## Index

```@contents
Pages = [
    "introduction.md",
]
Depth = 2:3
```

## [Table format](@id fields-shared-format)

The field tables have the following columns:

- **Field** is the key used in the YAML file.
- **Parameter** is the field of the Julia structure in the source package that receives the value.
  A dash (`-`) indicates that the field does not correspond to a field of the structure, *e.g.*, when it selects the type of the element through one of the mappings of `EnergyModelsInputs`.
- **Description** is a short description of the field followed by a list with up to three points:
  - *Kind* is the kind of the value, as described in the Section *[Kinds](@ref fields-shared-kinds)*.
  - *Restrictions* are the restrictions on the value that `EnergyModelsBase` checks when creating the model.
    The point is omitted if there are no restrictions.
  - *Optional* describes the behaviour for a missing field and *Required for* gives the condition under which the field must be provided.
    Fields without one of these points are required.

## [Common element fields](@id fields-shared-common)

The following fields are used with the same meaning by most node and transmission mode types.
They are repeated in the tables of the respective element types.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the element given as the name of the composite type. The mapping depends on the element, *e.g.*, `NODE_MAP` for nodes and `LINK_MAP` for links. **Kind:** `enum(MAP)` |
| `capacity` | `cap` | Installed capacity of the element in each operational period. **Kind:** `profile` |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` |
| `input` | `input` | Input resources of the element with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` |
| `output` | `output` | Output resources of the element with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` |
| `additional_data` | `data` | Extension data of the element as keys of `EXTDATA_MAP`. The fields of the chosen data types are provided next to the fields of the element. **Kind:** `[string]` **Restrictions:** at most one emission data type for each element. **Optional:** an empty array or a missing field results in no extension data. |

The implemented strings for `additional_data` are `EmissionsData` for the *[emission data](@ref fields-emb-emdata)* as well as `InvestmentData` and `StorageInvestmentData` for the *[investment data](@ref fields-emi-invdata)* if `EnergyModelsInvestments` is loaded.
Other packages can register additional strings as outlined in *[Add the types to the mapping](@ref ext-gen-new_pkg-map)*.

The field names follow the following rules:

- The field `type` and all fields ending with `_type` as well as the fields `storage_behavior` and `formulation` select a Julia type through a mapping of `EnergyModelsInputs`.
  The string is by convention the name of the Julia type, but can also be different.
- Fields starting with `resource_` are ids of resources.
- The fields `OPEX_variable` and `OPEX_fixed` are the operating expenses of an element.
  Storage nodes prefix these fields and the field `capacity` with the capacity they refer to, that is `charge_`, `level_`, or `discharge_`.
- Fields starting with `emissions_` belong to the emission data of an element.
- Fields of the form `invest_<capacity>_<field>` belong to the investment data of an element, in which `<capacity>` is `capacity`, `charge`, `level`, or `discharge`.
- The field `additional_data` lists the extension data of an element.
  The fields of the extension data are provided next to the fields of the element, *i.e.*, the same indentation level as the other fields of an element.

## [Storage element fields](@id fields-shared-stor)

Storage nodes share the fields for the storage behavior and for the storage capacities.
Both groups of fields are described in this section and repeated in the tables of the individual storage nodes.
The storage nodes are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-storage)*.

### [Storage behavior](@id fields-shared-stor-behav)

The storage behavior describes how the storage level evolves over the time structure, that is, whether the level is cyclic within a strategic period or a representative period or whether it accumulates.
The individual storage behaviors are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-storage-phil-parametric)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type. The implemented strings are `AccumulatingEmissions`, `CyclicRepresentative`, and `CyclicStrategic`. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |

The implemented storage behaviors are:

- [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic) enforces a cyclic storage level within each strategic period.
  The storage level at the end of a strategic period is equal to the level at its beginning, while the initial levels of the individual representative periods can differ.
- [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative) enforces a cyclic storage level within each representative period.
  Without representative periods, it corresponds to `CyclicStrategic`.
- [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions) accumulates all inflow within a strategic period, so that the change of the storage level over a strategic period can be positive or negative.
  It is designed for stored emissions, *e.g.*, CO₂ storages, and allows the storage node to serve as an emission point for the stored `ResourceEmit`.

Other packages can register additional storage behaviors in `STORAGEBEHAVIOR_MAP`, which are described in the documentation of the respective package, see *[Packages with an extension](@ref ext-gen-pkgs)*.

### [Storage capacities](@id fields-shared-stor-cap)

Storage nodes have up to three capacities, the `charge` capacity, the `level` capacity, and the `discharge` capacity.
The concept of the storage capacities is described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-storage-phil-capacities)*.
The capacities available for a given node type are listed in the table of the node type.
Each available capacity `<cap>` is described through a storage parameter type selected by the field `<cap>_parameters_type`.
The individual storage parameter types are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-nodes-stor_par)*.
The chosen storage parameter type determines which of the fields `<cap>_capacity`, `<cap>_OPEX_variable`, and `<cap>_OPEX_fixed` are required:

| Storage parameter type | `<cap>_capacity` | `<cap>_OPEX_variable` | `<cap>_OPEX_fixed` |
| :--- | :--- | :--- | :--- |
| [`StorCap`](@extref EnergyModelsBase.StorCap) | yes | no | no |
| [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex) | yes | yes | yes |
| [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar) | yes | yes | no |
| [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed) | yes | no | yes |
| [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) | no | yes | no |

The storage parameter type of the `level` capacity must include a capacity for all storage nodes.
Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used as `level_parameters_type`.
The same restriction applies to the `charge` and `discharge` capacities of node types that require a capacity for them, as stated in the tables of the node types.
A field that is not required for the chosen storage parameter type is ignored.

The fields are given for each available capacity `<cap>`:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `<cap>_parameters_type` | `-` | Storage parameter type of the capacity `<cap>` given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, `StorCapOpexFixed`, and `StorOpexVar`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `<cap>_capacity` | `capacity` | Installed capacity for `<cap>`, that is, *e.g.*, a power or mass flow for `charge` and `discharge` and an energy or mass for `level`. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `<cap>_OPEX_variable` | `opex_var` | Variable operating expense per unit of utilization of the capacity `<cap>`. **Kind:** `profile` |
| `<cap>_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity `<cap>` in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |

## [Kinds](@id fields-shared-kinds)

The following kinds are used:

| Kind | Accepted YAML value | Resulting Julia value |
| :--- | :--- | :--- |
| `profile` | A number, an array of numbers, a dictionary with the keys `type` and `values`, or a string | A `TimeProfile` as described below |
| `number` | A single number | A `Real` |
| `integer` | A single integer | An `Int` |
| `bool` | `true` or `false` | A `Bool` |
| `string` | A string | A `String` |
| `id(resource)` | The `id` of a resource as defined in `resources.yml` | The `Resource` instance |
| `id(node)` | The `id` of a node as defined in the case file | The `Node` instance |
| `name(area)` | The name or `id` of an area as defined in the case file | The `Area` instance |
| `[id(resource)]` | An array of resource `id`s | A `Vector{<:Resource}` |
| `[string]` | An array of strings | A `Vector{String}` |
| `{id: number}` | A dictionary with resource `id`s as keys and numbers as values | A `Dict{<:Resource, <:Real}` |
| `{id: profile}` | A dictionary with resource `id`s as keys and `profile`s as values | A `Dict{<:Resource, <:TimeProfile}` |
| `{id: element}` | A dictionary with element `id`s as keys and the fields of the respective element type as values | The created elements |
| `enum(MAP)` | One of the strings registered in the mapping `MAP` | The Julia type registered under the string |

### [Profiles](@id fields-shared-kinds-profile)

A `profile` is converted to a `TimeProfile` depending on the provided YAML value:

- A number results in a `FixedProfile` with the same value in all periods.
- An array of numbers results in a `StrategicProfile` with one value for each strategic period.
- A dictionary with the keys `type` and `values` results in the profile given by `type`, as outlined in the Section *[Profile dictionaries](@ref man-format-dict)*.
- A string is interpreted as the path to a CSV file as outlined in the Section *[CSV files](@ref man-format-csv)*.
- An empty value (`null`) results in a `FixedProfile` with the value 0.

All profiles must correspond to the time structure of the case, that is, an array must have one value for each strategic period.
An array of arrays is not supported and results in an error.
A CSV file with several values for the operational periods requires the column `op` or `part`, otherwise it results in an error.

### [Ids and dictionaries](@id fields-shared-kinds-id)

A dictionary is introduced in the YAML file through a separate line for each key with an additional indent.
The ids used in `id(resource)`, `id(node)`, `name(area)`, and the dictionary keys are matched against the `id`s defined in the input files.
A node is first matched by its exact `id`.
Within an area of `EnergyModelsGeography`, the `id` of a node is prefixed with the area id, *e.g.*, `oslo_` for the area `oslo`, and links within the area can use the `id` without the prefix.
If no node has this `id`, the first node whose `id` contains the given string is used.
A warning lists all candidates if the string is contained in the `id`s of several nodes.

### [Mappings](@id fields-shared-kinds-enum)

A field of the kind `enum(MAP)` selects a Julia type through the mapping `MAP` of `EnergyModelsInputs`.
A mapping is a dictionary with the accepted strings as keys and the corresponding Julia types as values.
The string is by convention the name of the Julia type, *e.g.*, `type: RefSource` selects the node type `RefSource` through `NODE_MAP`.
The string must match a key of the mapping exactly, including the capitalization.
Otherwise, the creation of the case fails with an `ArgumentError` that names the field.
The mappings `AREA_MAP` and `TRANSMODE_MAP` raise a `KeyError` instead.
The mappings `RESOURCE_MAP`, `NODE_MAP`, `LINK_MAP`, `EMISSIONSDATA_MAP`, `STORAGEBEHAVIOR_MAP`, and `STORAGEPARAMETERS_MAP` are always available.
The mappings `AREA_MAP` and `TRANSMODE_MAP` require `EnergyModelsGeography` while the mappings `INVTYPE_MAP` and `LIFEMODE_MAP` require `EnergyModelsInvestments`.
Extensions add their types to the mappings when the corresponding package is loaded.
The accepted strings hence depend on the loaded packages.
