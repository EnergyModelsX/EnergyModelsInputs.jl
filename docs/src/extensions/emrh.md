# [[`EnergyModelsRecedingHorizon`](https://energymodelsx.github.io/EnergyModelsRecedingHorizon.jl/) input](@id ext-EMRH)

The extension adds support for the different types defined in `EnergyModelsRecedingHorizon`.
This includes

- the [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) type [`InitData`](@extref EnergyModelsRecedingHorizon.InitData),
- the [`StorageBehavior`](@extref EnergyModelsBase nodes-storage-phil-parametric) type [`RecedingAccumulating`](@extref EnergyModelsRecedingHorizon.RecedingAccumulating) for modelling the accumulating behavior of [`Storage`](@extref EnergyModelsBase nodes-storage) nodes,
- the `EnergyModel` type [`RecHorOperationalModel`](@extref EnergyModelsRecedingHorizon.RecHorOperationalModel), and
- the introduced [`FutureValue`](@extref EnergyModelsRecedingHorizon man-fv) types:
  - [`TypeFutureValue`](@extref EnergyModelsRecedingHorizon man-fv-tev) for assigning a value to a variable of all types and
  - [`StorageValueCuts`](@extref EnergyModelsRecedingHorizon man-fv-sev) for calculating the value based on storage level cuts.

The field information for those types are given below.

!!! note "Function usage"
    The receding horizon functionality works different compared to the other packages.
    It is hence advised not to call the function [`setup_case_model`](@ref) as the created JuMP model is not utilized within the receding horizon framework.
    Instead, you should call the function [`setup_case`](@ref) which only creates the [`EnergyModel`](@extref EnergyModelsBase lib-pub-mod_data-types) and the [`Case`](@extref EnergyModelsBase lib-pub-case) types.

## Index

```@contents
Pages = [
    "emrh.md",
]
Depth = 2:3
```

## [[Initial data](@extref EnergyModelsRecedingHorizon.InitData)](@id ext-EMRH-InitData)

The individual fields of a `InitData` extension data are described in more detail in the *[documentation of `EnergyModelsRecedingHorizon`](@extref EnergyModelsRecedingHorizon how_to-adapt_elem-init)* and the *[respective docstring](@extref EnergyModelsRecedingHorizon.InitData)*.
The included type can be utilized for all subtypes of [`AbstractElement`](@extref EnergyModelsBase.AbstractElement).

The following points are important when including an `InitData` extension data:

- The `InitData` type must be introduced in the `additional_data` field as `InitialData`
- **`initial_data_value`**-(*`init_val_dict`*) is a dictionary with the variable that has initial data as key and the initial value for the variable as value.
  Dictionaries are introduced through a separate line with an additional indent in the YAML file.

## [[Receding accumulating](@extref EnergyModelsRecedingHorizon.RecedingAccumulating)](@id ext-EMRH-stor_behav)

The new storage behavior is introduced through the mapping function.
This implies you can add `RecedingAccumulating` to the field *[`storage_behavior` as outlined in the documentation](@ref man-field_info-emb-node-RefStorage)*.

## [[Receding horizon operational model](@extref EnergyModelsRecedingHorizon.RecHorOperationalModel)](@id ext-EMRH-model_type)

The creation of a receding horizon model type does not require any adjustments compared to the other energy model types.
This implies that the only difference is that you should provide [`RecHorOperationalModel`](@extref EnergyModelsRecedingHorizon.RecHorOperationalModel) to the function [`setup_case`](@ref).

## [[Future value types](@extref EnergyModelsRecedingHorizon lib-pub-fut_val)](@id ext-EMRH-fv)

The implementation of future values is requiring adjustments to your main `case.yml` file, similar to the implementation of `TransmissionMode`s and `Area`s *[as described in the corresponding section](@ref man-format-yaml-case)*.
The new main identifier for future value types is `future_values` on the top level.

!!! warning "Future values of abstract elements"
    The provided implementation allows theoretically to assign a future value to different subtypes of [`AbstractElement`](@extref EnergyModelsBase.AbstractElement), that is `Node`, `Link`, `Transmission`, or `Area`.
    It is however in the current stage limited by the implementation in `EnergyModelsRecedingHorizon` in which we only allow for assigning a future value to variables of `Node`s.

### [[Storage end values](@extref EnergyModelsRecedingHorizon.StorageValueCuts)](@id ext-EMRH-fv-sev)

The individual fields of a [`StorageValueCuts`](@extref EnergyModelsRecedingHorizon.StorageValueCuts) future value are described in more detail in the *[documentation of `EnergyModelsRecedingHorizon` and the corresponding docstrings](@extref EnergyModelsRecedingHorizon man-fv-sev)*.

- **`type`**-(*`-`*) is the used type of `FutureValue` with the composite type name, here `StorageValueCuts`.
- **`element`**-(*`-`*) is the direct subtype of `AbstractElement` that is used for the `StorageValueCuts`.
  If it is not declared, it is assumed that is relevant for `Node`s.
  This is also the only implemented approach within `EnergyModelsRecedingHorizon`.
- **`time`**-(*`time`*) is the time at which the `StorageValueCuts` are valid relative to the start of the operational
  period.
  It must be provided as integer.
- **`weight`**-(*`weight`*) is the weight of the `StorageValueCuts`.
- **`time_weight`**-(*`time_weight`*) is the time weight.
  If it is not provided, a value of 1 is assumed.
  Note that the exact value will be overwritten within the running of the model.
- **`cuts`**-(*`cuts`*) is a vector of the individual [`StorageValueCut`](@extref EnergyModelsRecedingHorizon.StorageValueCut)s that are used for calculating the future value.
  It can be provided through two approaches, either using a `Vector` in which you explicitly state all coefficients and bounds or two individual fields pointing towards the CSV files:
  1. Vector based approach:\
     Each individual cut (entry of the vector) has the following fields:
     - **`coefficients`**-(*`coeffs`*) are the cut coefficients for the individual storages that are included for calculating the future value based on the storage level.
       The coefficients are provided as dictionary in the YAML file with the keys representing the `id` of the storage and the value within the cut equation.
     - **`bound`**-(*`rhs`*) is the right hand side constant for the specific cut.
  2. Field based approach:\
     You must specify the following fields as a subfield to `cuts`:
     - **`coefficients`**-(*`coeffs`*) with the relative directory of the CSV file.
       The CSV file must have the header `cut` corresponding to a unique value representing the cut, `element` corresponding to the `id` of the storage for which this row is applying, and `value` corresponding to the cut coefficient.
       It is possible to have multiple elements for the same cut.
     - **`bounds`**-(*`rhs`*) with the relative directory of the CSV file.
       The CSV file must have the header `cut` corresponding to a unique value representing the cut and `value` corresponding to the right hand side content for the specific cut.
     The column `cut` links both the `coefficients` and the `bounds` CSV files.

  !!! warning "Representation of the cuts"
      While both approaches are working, it is important that you 1) utilize the correct headers and 2) be certain about your value for the cut.
      It is advised to look at the *[`EnergyModelsRecedingHorizon` example](https://gitlab.sintef.no/clean_export/energymodelsinputs.jl/-/blob/main/examples/example_EMRH.jl?ref_type=heads)* to understand how the input should be structured.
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

### [[Type end values](@extref EnergyModelsRecedingHorizon.TypeFutureValue)](@id ext-EMRH-fv-tev)

The individual fields of a [`TypeFutureValue`](@extref EnergyModelsRecedingHorizon.TypeFutureValue) are described in more detail in the *[documentation of `EnergyModelsRecedingHorizon` and the corresponding docstrings](@extref EnergyModelsRecedingHorizon man-fv-tev)*.

- **`type`**-(*`-`*) is the used type of `FutureValue` with the composite type name, here `TypeFutureValue`.
- **`element`**-(*`-`*) is the direct subtype of `AbstractElement` that is used for the `TypeFutureValue`.
  If it is not declared, it is assumed that is relevant for `Node`s.
  This is also the only implemented approach within `EnergyModelsRecedingHorizon`.
- **`element_type`**-(*`element_type`*) is the specific element type for which a future value should be introduced.
  Currently, only subtypes of `Node`s are implemented within `EnergyModelsRecedingHorizon`.
- **`future_value`**-(*`val_dict`*) is a dictionary in which the keys correspond to the variables and the values to the actual value used in the future value calculation.

An example for the introduction of a type end values is given by the following YAML excerpt:

```yaml
future_values:
  sink_type:
    type: TypeFutureValue
    element_type: RefSink
    future_value:
      cap_use: 10
```

This excerpt results in an end value for all `RefSink` subtypes for the variable ``\texttt{cap_use}``.
This implies that the utilization of a `RefSink` in the last operational period is penalized by a value of 10.

```math
\texttt{future\_value}[v] = \sum_{n ∈ N^{\text{RefSink}}} 10 \sum_{n \in N^{sub}} \texttt{cap_use}(n, last(t))
```

!!! warning "Possible variables"
    As outlined in the *[documentation of `EnergyModelsRecedingHorizon`](@extref EnergyModelsRecedingHorizon man-fv-tev)*, it is only possible to provide variables that are indexed over the `AbstractElement` as first index and the operational period for the second index.
    Other variables cannot be assigned a future value using this type.
