# [[`EnergyModelsHydrogen`](https://energymodelsx.github.io/EnergyModelsHydrogen.jl/) input](@id ext-EMH2)

The extension adds support for the node types defined in `EnergyModelsHydrogen`: `SimpleElectrolyzer`, `Electrolyzer`, `SimpleHydrogenStorage`, `HydrogenStorage`, and `Reformer`.
The field information for those types are given below.

## Index

```@contents
Pages = [
    "emh2.md",
]
Depth = 2:3
```

## [[Electrolyzer nodes](@extref EnergyModelsHydrogen lib-pub-nodes-elect)](@id ext-EMH2-nodes-elec)

The individual fields of [`Electrolyzer`](@extref EnergyModelsHydrogen.Electrolyzer) and [`SimpleElectrolyzer`](@extref EnergyModelsHydrogen.SimpleElectrolyzer) nodes are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-elec)*.
These fields are identical.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `SimpleElectrolyzer` or `Electrolyzer`.
- **`load_limits_type`**-(*`-`*) is the used type for the load limits.
  The type is defined in `LOAD_MAP`.\
  The currently implemented string is
  [`LoadLimits`](@extref EnergyModelsHydrogen.LoadLimits) corresponding to both an upper and a lower limit.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`input`**-(*`input`*) are the ids of input `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Emission data is not allowed for this node type.\
  The currently implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded).
- **`minimum_load`**-(*`min`* of the `LoadLimit` type) is the minimum load at which the electrolyzer unit must operate.
  As an alternative, the electrolyzer can also be turned off entirely.
- **`maximum_load`**-(*`max`* of the `LoadLimit` type) is the maximum load at which the electrolyzer unit can operate.
- **`degradation_rate`**-(*`degradation_rate`*) is the degradation rate of the electrolyzer stack in %/1000h.
- **`stack_replacement_cost`**-(*`stack_replacement_cost`*) is the relative cost for replacing the electrolyzer stack.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`stack_lifetime`**-(*`stack_lifetime`*) is the lifetime of the electrolyzer stack.

## [[Storage nodes](@extref EnergyModelsHydrogen lib-pub-nodes-h2_stor)](@id ext-EMH2-nodes-h2_storage)

### [SimpleHydrogenStorage](@id ext-EMH2-nodes-h2_storage-SimpleHydrogenStorage)

The individual fields of a [`SimpleHydrogenStorage`](@extref EnergyModelsHydrogen.SimpleHydrogenStorage) node are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-h2_storage)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `SimpleHydrogenStorage`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
- **`charge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the charge capacity of the storage node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the storage node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`input`*) are the ids of the input `Resource`s and corresponding conversion values.
  The conversion value for the stored `Resource` is not considered.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
  The conversion values for all `Resource`s are not considered.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).
- **`discharge_to_charge`**-(*`discharge_charge`*) is the ratio between the charge capacity and the discharge usage.
- **`level_to_charge`**-(*`level_charge`*) is ratio between the maximum installed level and the charge capacities.
  It is used for checking the node or, if investments, are included, to provide an upper bound on the potential investments in the charge capacity.

!!! note "Fields for storage parameters"
    `SimpleHydrogenStorage` nodes require the specification of a capacity for charge and level parameters.
    Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `charge_parameters_type` and `level_parameters_type`.
    Additional parameters **must** be specified depending on the chosen parameter types.
    These parameters are described in detail in the *[section on storage parameter fields](@ref man-field_info-emb-node-RefStorage-stor_par)*.

### [HydrogenStorage](@id ext-EMH2-nodes-h2_storage-HydrogenStorage)

The individual fields of a [`HydrogenStorage`](@extref EnergyModelsHydrogen.HydrogenStorage) node are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-h2_storage)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `HydrogenStorage`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
- **`charge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the charge capacity of the storage node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the storage node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
  !!! warning "Parameter types"
      `HydrogenStorage` nodes require the specification of a capacity for both the charge and level parameters.
      Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used.
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`resource_electricity`**-(*`el_res`*) is the electricity `Resource`'s id.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).
- **`discharge_to_charge`**-(*`discharge_charge`*) is the ratio between the charge capacity and the discharge usage.
- **`level_to_charge`**-(*`level_charge`*) is ratio between the maximum installed level and the charge capacities.
  It is used for checking the node or, if investments, are included, to provide an upper bound on the potential investments in the charge capacity.
- **`pressure_minimum`**-(*`p_min`*) is the minimum pressure of the hydrogen storage.
- **`pressure_charge`**-(*`p_charge`*) is the charging pressure of the hydrogen storage.
- **`pressure_maximum`**-(*`p_max`*) is the maximum pressure of the hydrogen storage.

!!! note "Fields for storage parameters"
    `HydrogenStorage` nodes require the specification of a capacity for charge and level parameters.
    Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `charge_parameters_type` and `level_parameters_type`.
    Additional parameters **must** be specified depending on the chosen parameter types.
    These parameters are described in detail in the *[section on storage parameter fields](@ref man-field_info-emb-node-RefStorage-stor_par)*.

## [[Reformer](@extref EnergyModelsHydrogen.Reformer)](@id ext-EMH2-nodes-ref)

The individual fields of a [`Reformer`](@extref EnergyModelsHydrogen.Reformer) node are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-ref)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here  `Reformer`.
- **`load_limits_type`**-(*`-`*) is the used type for the load limits.
  The type is defined in `LOAD_MAP`.\
  The currently implemented string is
  [`LoadLimits`](@extref EnergyModelsHydrogen.LoadLimits) corresponding to both an upper and a lower limit.
- **`ramp_parameter_type`**-(*`-`*) is the used type for the ramping constraints.
  The type is defined in `Ramp_MAP`.\
  The currently implemented string is
  [`RampBi`](@extref EnergyModelsHydrogen.RampBi),
  [`RampUp`](@extref EnergyModelsHydrogen.RampUp),
  [`RampDown`](@extref EnergyModelsHydrogen.RampDown), and
  [`RampNone`](@extref EnergyModelsHydrogen.RampNone).
  If the value is not specified, it is assumed that no ramping constraints are included.
  This is also explained in the *[documentation](@extref EnergyModelsHydrogen lib-pub-add-ramping)*
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`input`**-(*`input`*) are the ids of input `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)* and *[additional emission data](@ref man-field_info-emb-emdata)*.\
  The currently implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded)
- **`minimum_load`**-(*`min`* of the `LoadLimit` type) is the minimum load at which the electrolyzer unit must operate.
  As an alternative, the electrolyzer can also be turned off entirely.
- **`maximum_load`**-(*`max`* of the `LoadLimit` type) is the maximum load at which the electrolyzer unit can operate.
- **`commit_startup_OPEX`**-(*`opex`* of the `CommitParameters` type) is the fixed operating expense when the reformer is starting up.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`commit_startup_time`**-(*`opex`* of the `CommitParameters` type) is the required time for starting the process.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`commit_shutdown_OPEX`**-(*`opex`* of the `CommitParameters` type) is the fixed operating expense when the reformer is shutting down.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`commit_shutdown_time`**-(*`opex`* of the `CommitParameters` type) is the required time for shutting the process down.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`commit_offline_OPEX`**-(*`opex`* of the `CommitParameters` type) is the fixed operating expense when the reformer is offline.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`commit_offline_time`**-(*`opex`* of the `CommitParameters` type) is the minimum required time in offline state.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
Depending on the the chosen ramp `ramp_parameter_type`, you can also specify:

- **`ramp_limit_up`**-(*`up`* of the `AbstractRampParameters` type) is the limit for a relative increase in capacity utilization.
- **`ramp_limit_down`**-(*`down`* of the `AbstractRampParameters` type) is the limit for a relative decrease in capacity utilization.
- **`ramp_limit`**-(*`up`* and *`down`* of the `AbstractRampParameters` type) is the input of you want to specify a single limit for both up and down ramping.

!!! warning "Specifying ramping parameters"
    It is always possible to specify `ramp_limit` and not the other two parameters.
    However, if you use `RampBi` and specify `ramp_limit` and either `ramp_limit_up` or `ramp_limit_down`, it will utilize the value specified in `ramp_limit` for both directions.
