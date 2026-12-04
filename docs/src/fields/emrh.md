# [`EnergyModelsRecedingHorizon` input](@id fields-emrh)

[`EnergyModelsRecedingHorizon`](https://energymodelsx.github.io/EnergyModelsRecedingHorizon.jl/) extends `EnergyModelsBase` with a receding horizon framework for operational models.
The extension adds support for

- the [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) type [`InitData`](@extref EnergyModelsRecedingHorizon.InitData),
- the [`StorageBehavior`](@extref EnergyModelsBase nodes-storage-phil-parametric) type [`RecedingAccumulating`](@extref EnergyModelsRecedingHorizon.RecedingAccumulating) for modelling the accumulating behavior of [`Storage`](@extref EnergyModelsBase nodes-storage) nodes,
- the `EnergyModel` type [`RecHorOperationalModel`](@extref EnergyModelsRecedingHorizon.RecHorOperationalModel), and
- the [`FutureValue`](@extref EnergyModelsRecedingHorizon man-fv) types:
  - [`TypeFutureValue`](@extref EnergyModelsRecedingHorizon man-fv-tev) for assigning a value to a variable of all elements of a type and
  - [`StorageValueCuts`](@extref EnergyModelsRecedingHorizon man-fv-sev) for calculating the value based on storage level cuts.

The fields are described in tables with the columns and kinds explained in the *[introduction to the field reference](@ref fields-intro)*.
The additional kinds and mappings of the extension are explained in the Section *[Kinds](@ref fields-emrh-kinds)*.

!!! note "Function usage"
    The receding horizon functionality works differently compared to the other packages.
    It is hence advised not to call the function [`setup_case_model`](@ref) as the created JuMP model is not utilized within the receding horizon framework.
    Instead, you should call the function [`setup_case`](@ref) which only creates the [`EnergyModel`](@extref EnergyModelsBase lib-pub-mod_data-types) and the [`Case`](@extref EnergyModelsBase lib-pub-case) types.

## Index

```@contents
Pages = [
    "emrh.md",
]
Depth = 2:3
```

## [Kinds](@id fields-emrh-kinds)

The extension uses the kinds explained in the Section *[Kinds](@ref fields-shared-kinds)* of the introduction to the field reference and in addition the following kinds:

| Kind | Accepted YAML value | Resulting Julia value |
| :--- | :--- | :--- |
| `{string: number}` | A dictionary with variable names as keys and numbers as values | A `Dict{Symbol, <:Real}` |
| `{id(node): profile}` | A dictionary with node `id`s as keys and `profile`s as values | A `Vector{<:ElementValue}` |
| `element` | The fields of a sub-element with an additional indent | The created sub-element |
| `[element]` | An array of sub-elements, each given through its fields | A `Vector` of the created sub-elements |

### [Variable dictionaries](@id fields-emrh-kinds-var)

A dictionary of the kind `{string: number}` assigns a value to variables of the optimization model.
The keys are the names of the variables without the leading colon, *e.g.*, `cap_use` or `stor_level`.
They are converted to `Symbol`s.

### [Node dictionaries](@id fields-emrh-kinds-node)

A dictionary of the kind `{id(node): profile}` assigns a value to individual nodes.
The keys are matched against the node `id`s as described in the Section *[Ids and dictionaries](@ref fields-shared-kinds-id)*.
Each value is either a number or a `profile`, and the resulting pairs of node and value are stored as [`ElementValue`](@extref EnergyModelsRecedingHorizon.ElementValue)s.

### [Sub-elements](@id fields-emrh-kinds-elem)

A sub-element is a part of an element that has its own fields, *e.g.*, an individual cut of a `StorageValueCuts`.
The fields of the sub-element are described in a separate table below the table of the element.
The kind `[element]` is an array in which each entry starts with a dash (`-`) followed by the fields of the sub-element.

### [Mappings](@id fields-emrh-kinds-enum)

The extension registers `InitialData` in `EXTDATA_MAP` and `RecedingAccumulating` in `STORAGEBEHAVIOR_MAP`, as described in the Section *[Mappings](@ref fields-shared-kinds-enum)* of the introduction to the field reference.
It introduces in addition the mapping `FUTURE_VALUE_MAP` for the field `type` of the future values with the strings `TypeFutureValue` and `StorageValueCuts`.
The mapping is only available if `EnergyModelsRecedingHorizon` is loaded.
The field `element` of the future values uses the mapping `ELEMENT_MAP` with the strings `Node`, `Link`, and, if `EnergyModelsGeography` is loaded, `Area`.

## [Initial data](@id fields-emrh-InitData)

The individual fields of an [`InitData`](@extref EnergyModelsRecedingHorizon.InitData) extension data are described in more detail in the *[documentation of `EnergyModelsRecedingHorizon`](@extref EnergyModelsRecedingHorizon how_to-adapt_elem-init)*.
Initial data provide the values of variables at the beginning of the analysis.
They are added to an element through the value `InitialData` in the field `additional_data` and can be used for all subtypes of [`AbstractElement`](@extref EnergyModelsBase.AbstractElement).

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `initial_data_value` | `init_val_dict` | Initial values of the variables with the variable names as keys, *e.g.*, `stor_level`. **Kind:** `{string: number}` **Restrictions:** only with a `RecHorOperationalModel`, ignored with a warning for other model types. |

## [Receding accumulating](@id fields-emrh-stor_behav)

The storage behavior [`RecedingAccumulating`](@extref EnergyModelsRecedingHorizon.RecedingAccumulating) is registered in `STORAGEBEHAVIOR_MAP`.
It can hence be used with the value `RecedingAccumulating` in the field `storage_behavior` of storage nodes, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*.
It does not require additional fields.

## [Receding horizon operational model](@id fields-emrh-model)

The receding horizon model type [`RecHorOperationalModel`](@extref EnergyModelsRecedingHorizon.RecHorOperationalModel) uses the same fields in the file `global_data.yml` as an `OperationalModel`, as described for `EnergyModelsBase` in the Section *[Energy models](@ref fields-emb-model)*.
The only difference is that you provide `RecHorOperationalModel` as model type to the function [`setup_case`](@ref).

## [Future value types](@id fields-emrh-fv)

The *[future value types](@extref EnergyModelsRecedingHorizon lib-pub-fut_val)* are defined in the case file below the top-level key `future_values`, similar to `areas` and `transmissions` *[as described in the corresponding section](@ref man-format-yaml-case)*.
The key of each future value is used as the id of a `StorageValueCuts`.

!!! warning "Future values of abstract elements"
    The implementation allows in theory to assign a future value to the subtypes of [`AbstractElement`](@extref EnergyModelsBase.AbstractElement) registered in `ELEMENT_MAP`, that is `Node`, `Link`, or `Area`.
    It is however in the current stage limited by the implementation in `EnergyModelsRecedingHorizon` which only allows for assigning a future value to variables of `Node`s.
    Other elements can be used by new future value types, as described in the Section *[Future values of the new elements](@ref how_to-add_elem_coll-fv)*.

### [Storage end values](@id fields-emrh-fv-sev)

The individual fields of a [`StorageValueCuts`](@extref EnergyModelsRecedingHorizon.StorageValueCuts) future value are described in more detail in the *[documentation of `EnergyModelsRecedingHorizon` and the corresponding docstrings](@extref EnergyModelsRecedingHorizon man-fv-sev)*.
The future value is calculated from a set of cuts on the storage levels of the given nodes.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the future value given as the name of the composite type, here `StorageValueCuts`. **Kind:** `enum(FUTURE_VALUE_MAP)` |
| `element` | `-` | Subtype of `AbstractElement` to which the cuts apply. **Kind:** `enum(ELEMENT_MAP)` **Restrictions:** `Node`, as `EnergyModelsRecedingHorizon` only supports storage value cuts for nodes; other values result in an `ArgumentError`. **Optional:** `Node` is used if the field is not provided. |
| `time` | `time` | Time at which the cuts are valid relative to the start of the operational period. **Kind:** `integer` |
| `weight` | `weight` | Weight of the cuts in the objective function, *e.g.*, if the end of the optimization horizon lies between two sets of cuts. **Kind:** `number` |
| `time_weight` | `time_weight` | Weight of the cuts in the objective function due to the elapsed time. The value is overwritten when running the model. **Kind:** `number` **Optional:** a value of 1 is used if the field is not provided. |
| `cuts` | `cuts` | Individual [`StorageValueCut`](@extref EnergyModelsRecedingHorizon.StorageValueCut)s of the future value, provided either as an array with one entry for each cut or as a sub-element pointing to two CSV files, as described below. **Kind:** `[element]` or `element` |

The array approach states each cut explicitly as an entry of the array with the following fields:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `coefficients` | `coeffs` | Cut coefficients with the ids of the storage nodes as keys and the coefficients as values. **Kind:** `{id(node): profile}` **Restrictions:** only `Storage` nodes; other nodes result in an `ArgumentError`. |
| `bound` | `rhs` | Right hand side constant of the cut. **Kind:** `number` |

The CSV approach provides all cuts through two CSV files with the following fields:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `coefficients` | `coeffs` | Path to the CSV file with the cut coefficients. The file has the columns `cut` with the identifier of the cut, `element` with the id of the storage node, and `value` with the coefficient as number or as path to a CSV file of a `profile`. A cut can have several rows for different storage nodes. **Kind:** `string` **Restrictions:** only `Storage` nodes in the column `element`; other nodes result in an `ArgumentError`. |
| `bounds` | `rhs` | Path to the CSV file with the right hand side constants. The file has the columns `cut` with the identifier of the cut and `value` with the right hand side constant. **Kind:** `string` |

The column `cut` links the rows of both CSV files.

!!! warning "Representation of the cuts"
    While both approaches are working, it is important that you 1) utilize the correct headers and 2) be certain about your value for the cut.
    It is advised to look at the *[`EnergyModelsRecedingHorizon` example](https://github.com/EnergyModelsX/EnergyModelsInputs.jl/blob/main/examples/example_EMRH.jl)* to understand how the input should be structured.
    Both approaches are included within the example.

An example for the introduction of a storage value cuts is given by the following YAML excerpt:

```yaml
future_values:
  time_0:
    type: StorageValueCuts
    time: 0
    weight: 1
    cuts:
      - coefficients:
          co2_storage: -50
        bound: 0
      - coefficients:
          co2_storage: -40
        bound: 250
```

This excerpt provides storage value cuts with the id `time_0` that are valid at time step 0, correspond to `Node`s as `AbstractElement`s, and have a weight of 1.
Two individual cuts are provided for the set of cuts given by the following inequality equations:

```math
\begin{aligned}
    \texttt{future\_value}[v] -50 \times \texttt{stor\_level}[co2\_storage,t_{end}] & \leq 0 \\
    \texttt{future\_value}[v] -40 \times \texttt{stor\_level}[co2\_storage,t_{end}] & \leq 250
\end{aligned}
```

!!! tip
    The actual equations and concept of storage end values is explained within *[the documentation of `EnergyModelsRecedingHorizon`](@extref EnergyModelsRecedingHorizon man-fv-sev)*.

### [Type end values](@id fields-emrh-fv-tev)

The individual fields of a [`TypeFutureValue`](@extref EnergyModelsRecedingHorizon.TypeFutureValue) are described in more detail in the *[documentation of `EnergyModelsRecedingHorizon` and the corresponding docstrings](@extref EnergyModelsRecedingHorizon man-fv-tev)*.
The future value assigns a value to variables of all elements of a given type in the last operational period.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the future value given as the name of the composite type, here `TypeFutureValue`. **Kind:** `enum(FUTURE_VALUE_MAP)` |
| `element` | `-` | Subtype of `AbstractElement` of the element type. **Kind:** `enum(ELEMENT_MAP)` **Restrictions:** `Node`, as `EnergyModelsRecedingHorizon` only supports type future values for nodes; other values result in an `ArgumentError`. **Optional:** `Node` is used if the field is not provided. |
| `element_type` | `element_type` | Type of the elements to which the future value applies given as the name of the composite type, *e.g.*, `RefSink`. **Kind:** `enum(NODE_MAP)` |
| `future_value` | `val_dict` | Values used in the future value calculation with the variable names as keys. **Kind:** `{string: number}` **Restrictions:** variables indexed over the element as first index and the operational period as second index. |

An example for the introduction of a type end values is given by the following YAML excerpt:

```yaml
future_values:
  sink_type:
    type: TypeFutureValue
    element_type: RefSink
    future_value:
      cap_use: 10
```

This excerpt results in an end value for all `RefSink` subtypes for the variable ``\texttt{cap\_use}``.
This implies that the utilization of a `RefSink` in the last operational period is penalized by a value of 10.

```math
\texttt{future\_value}[v] = \sum_{n \in N^{\text{RefSink}}} 10 \texttt{cap\_use}(n, last(t))
```

!!! warning "Possible variables"
    As outlined in the *[documentation of `EnergyModelsRecedingHorizon`](@extref EnergyModelsRecedingHorizon man-fv-tev)*, it is only possible to provide variables that are indexed over the `AbstractElement` as first index and the operational period for the second index.
    Other variables cannot be assigned a future value using this type.
