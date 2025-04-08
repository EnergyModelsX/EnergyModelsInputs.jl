# [[`EnergyModelsHydrogen`](https://energymodelsx.github.io/EnergyModelsHydrogen.jl/) input](@id ext-EMH2)

The extension adds support for the node types defined in `EnergyModelsHydrogen`: `SimpleElectrolyzer`, `Electrolyzer`, `SimpleHydrogenStorage`, and `HydrogenStorage`.
The field information for those types are given below.

## [[Electrolyzer nodes](@extref EnergyModelsHydrogen nodes-elec)](@id ext-EMH2-nodes-elec)

The individual fields of [`Electrolyzer`](@extref EnergyModelsHydrogen.Electrolyzer) and [`SimpleElectrolyzer`](@extref EnergyModelsHydrogen.SimpleElectrolyzer) nodes are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-elec)*.
These fields are identiccal.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `SimpleElectrolyzer` or `Electrolyzer`.
- **`load_limits_type`**-(*`-`*) is the use type for the load limits.
  The type is defined in `LOAD_MAP`.\
  The currently implemented string is
  [`LoadLimits`](@extref EnergyModelsHydrogen.LoadLimits) corresponding to both an upper and a lower limit.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`input`**-(*`input`*) are the ids of input `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of `ExtraData` as defined in `EXTRADATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Emission data is not allowed for this node type.\
  The currently implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded).
- **`minimum_load`**-(*`min`* of the `LoadLimit` type) is the minimum load at which the electrolyzer unit must operate.
  As an alternative, the electrolyzer can also be turned off entirely.
- **`maximum_load`**-(*`max`* of the `LoadLimit` type) is the maximum load at which the electrolyzer unit can operate.
- **`degradation_rate`**-(*`degradation_rate`*) is the degradation rate of the electrolyzer stack in %/1000h.
- **`stack_replacement_cost`**-(*`stack_replacement_cost`*) is the relative cost for replacing the electrolyzer stack.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`stack_lifetime`**-(*`stack_lifetime`*) is the lifetime of the electrolyzer stack.

## [[Storage nodes](@extref EnergyModelsHydrogen nodes-h2_storage)](@id ext-EMH2-nodes-h2_storage)

### [SimpleHydrogenStorage](@id ext-EMH2-nodes-h2_storage-SimpleHydrogenStorage)

The individual fields of a [`SimpleHydrogenStorage`](@extref EnergyModelsHydrogen.SimpleHydrogenStorage) node are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-h2_storage)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `SimpleHydrogenStorage`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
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
      `SimpleHydrogenStorage` nodes require the specification of a capacity for both the charge and level parameters.
      Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used.
- **`stored_resource`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`input`*) are the ids of the input `Resource`s and corresponding conversion values.
  The conversion value for the stored `Resource` is not considered.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
  The conversion values for all `Resource`s are not considered.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of `ExtraData` as defined in `EXTRADATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).
- **`charge_capacity`**-(*`capacity`*) is the installed storage charge capacity, that is, *e.g.*, power or mass flow.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_to_charge`**-(*`discharge_charge`*) is the ratio between the charge capacity and the discharge usage.
- **`level_to_charge`**-(*`level_charge`*) is ratio between the maximum installed level and the charge capacities.
  It is used for checking the node or, if investments, are included, to provide an upper bound on the potential investments in the charge capacity.

The following parameters are optional and depend on the chosen `level_parameters_type` and `charge_parameters_type`.

- **`charge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense for charging the storage node.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`charge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage charge capacity.
- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the level capacity.

### [HydrogenStorage](@id ext-EMH2-nodes-h2_storage-HydrogenStorage)

The individual fields of a [`HydrogenStorage`](@extref EnergyModelsHydrogen.HydrogenStorage) node are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-h2_storage)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `HydrogenStorage`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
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
- **`stored_resource`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`electricity_resource`**-(*`el_res`*) is the electricity `Resource`'s id.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of `ExtraData` as defined in `EXTRADATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).
- **`charge_capacity`**-(*`capacity`*) is the installed storage charge capacity, that is, *e.g.*, power or mass flow.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_to_charge`**-(*`discharge_charge`*) is the ratio between the charge capacity and the discharge usage.
- **`level_to_charge`**-(*`level_charge`*) is ratio between the maximum installed level and the charge capacities.
  It is used for checking the node or, if investments, are included, to provide an upper bound on the potential investments in the charge capacity.
- **`pressure_minimum`**-(*`p_min`*) is the minimum pressure of the hydrogen storage.
- **`pressure_charge`**-(*`p_charge`*) is the charging pressure of the hydrogen storage.
- **`pressure_maximum`**-(*`p_max`*) is the maximum pressure of the hydrogen storage.

The following parameters are optional and depend on the chosen `level_parameters_type` and `charge_parameters_type`.

- **`charge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense for charging the storage node.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`charge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage charge capacity.
- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the level capacity.
