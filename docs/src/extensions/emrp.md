# [[`EnergyModelsRenewableProducers`](https://energymodelsx.github.io/EnergyModelsRenewableProducers.jl/) input](@id ext-EMRP)

The extension adds support for the node types defined in `EnergyModelsRenewableProducers`: `NonDisRES`, `HydroStor`, `PumpedHydroStor`, `HydroReservoir`, `HydroGate`, `HydroGenerator`, `HydroPump`, `Battery`, and `ReserveBattery`.
The field information for those types are given below.

## [[Non dispatchable renewable energy sources](@extref EnergyModelsRenewableProducers nodes-nondisres)](@id ext-EMRP-NonDisRES)

The individual fields of a `NonDisRES` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-nondisres)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `NonDisRES`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`profile`**-(*`profile`*) is a capacity factor.
  It is used as a multiplier to the installed capacity to represent the maximum actual capacity in each operational period.
  The profile should be provided as `OperationalProfile` or at least as `RepresentativeProfile` to account for variations.
  In addition, all values must be in the range [0, 1].
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*); but the use of a string is expected.
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)* and *[additional emission data](@ref man-field_info-emb-emdata)*.\
  The currently implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded).

## [[Simple hydropower nodes](@extref EnergyModelsRenewableProducers nodes-hydro_power)](@id ext-EMRP-hydro_power)

### [HydroStor](@id ext-EMRP-hydro_power-HydroStor)

The individual fields of a `HydroStor` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-hydro_power)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `HydroStor`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`discharge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the discharge capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
  !!! warning "Parameter types"
      `HydroStor` nodes require the specification of a capacity for both the level and discharge parameters.
      Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used.
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_capacity`**-(*`capacity`*) is the installed hydropower discharge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_initial`**-(*`stor_res`*) is the amount of electricity stored in the reservoir at the beginning of each strategic period as a fraction of the installed storage capacity.\
  All values have to be in the range [0,1].
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_inflow`**-(*`stor_res`*) is the potential electricity flowing into the reservoir in each operational period.
  It is depending on rivers flowing into the reservoir or rainfall.
  The inflow has to be able, in combination with the initial level, to provide the required minimum level in the first operational period of each strategic period.
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_min`**-(*`stor_res`*) is a lower bound on the usage of the storage node in each operational period.\
  This lower bound can be enforced by regulators to maintain a minimum amount of available stored electricity.
  The current implementation does not allow for a violation of the constraint, although this can be implemented in a latter stage.
  All values have to be in the range [0,1].
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`output`*) are the stored (input) `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).

The following parameters are optional and depend on the chosen `level_parameters_type` and `discharge_parameters_type`.

- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the level capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the level capacity.
- **`discharge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit received from the storage.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense related to the discharge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage discharge capacity.

### [PumpedHydroStor](@id ext-EMRP-hydro_power-PumpedHydroStor)

The individual fields of a `PumpedHydroStor` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-hydro_power)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `PumpedHydroStor`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
- **`charge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the charge capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`discharge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the discharge capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
  !!! warning "Parameter types"
      `PumpedHydroStor` nodes require the specification of a capacity for both the level and discharge parameters.
      Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used.
- **`charge_capacity`**-(*`capacity`*) is the installed hydropower charge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_capacity`**-(*`capacity`*) is the installed hydropower discharge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_initial`**-(*`stor_res`*) is the amount of electricity stored in the reservoir at the beginning of each strategic period as a fraction of the installed storage capacity.\
  All values have to be in the range [0,1].
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_inflow`**-(*`stor_res`*) is the potential electricity flowing into the reservoir in each operational period.
  It is depending on rivers flowing into the reservoir or rainfall.
  The inflow has to be able, in combination with the initial level, to provide the required minimum level in the first operational period of each strategic period.
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_min`**-(*`stor_res`*) is a lower bound on the usage of the storage node in each operational period.\
  This lower bound can be enforced by regulators to maintain a minimum amount of available stored electricity.
  The current implementation does not allow for a violation of the constraint, although this can be implemented in a latter stage.
  All values have to be in the range [0,1].
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`output`*) are the stored (input) `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).

The following parameters are optional and depend on the chosen `level_parameters_type`, `discharge_parameters_type` and `charge_parameters_type`.

- **`charge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense for charging the storage node.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`charge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the charge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage charge capacity.
- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the level capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the level capacity.
- **`discharge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit received from the storage.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense related to the discharge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage discharge capacity.

## [[Detailed hydropower nodes](@extref EnergyModelsRenewableProducers nodes-det_hydro_power)](@id ext-EMRP-det_hydro_power)

### [HydroReservoir](@id ext-EMRP-det_hydro_power-HydroReservoir)

The individual fields of a `HydroReservoir` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-det_hydro_power-reservoir)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `HydroReservoir`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_inflow`**-(*`stor_res`*) is the potential electricity flowing into the reservoir in each operational period.
  It is depending on rivers flowing into the reservoir or rainfall.
  The inflow has to be able, in combination with the initial level, to provide the required minimum level in the first operational period of each strategic period.
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded) and the individual *[scheduling constraints types](@ref ext-EMRP-det_hydro_power-sched-con)* (`EqualSchedule`, `MaxSchedule`, and `MinSchedule`).

The following parameters are optional and depend on the chosen `level_parameters_type` and `discharge_parameters_type`.

- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the level capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the level capacity.

### [HydroGate](@id ext-EMRP-det_hydro_power-HydroGate)

The individual fields of a `HydroGate` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-det_hydro_power-gate)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `HydroGate`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_water`**-(*`resource`*) is the used water resource within the drainage area.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)* and *[additional emission data](@ref man-field_info-emb-emdata)*.\
  The currently implemented strings are `EmissionsData`, the individual *[scheduling constraints types](@ref ext-EMRP-det_hydro_power-sched-con)* (`EqualSchedule`, `MaxSchedule`, and `MinSchedule`), and `InvestmentData` (if `EnergyModelsInvestments` is loaded).

### [HydroGenerator and HydroPump](@id ext-EMRP-det_hydro_power-HydroGenerator_HydroPump)

The individual fields of a `HydroGenerator` and `HydroPump` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-det_hydro_power)*.
The fields are the same for both node types.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `HydroGenerator` or `HydroPump`.
- **`pq_type`**-(*`-`*) is the chosen type for representing the relationship between the generated power (*P*) and water flow (*Q*).
  They are defined in `PQ_MAP`.\
  The currently implemented string is
  [`PqPoints`](@extref EnergyModelsRenewableProducers.PqPoints).
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_electricity`**-(*`resource`*) is the used electricity resource.
- **`resource_water`**-(*`resource`*) is the used water resource within the drainage area.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)* and *[additional emission data](@ref man-field_info-emb-emdata)*.\
  The currently implemented strings are `EmissionsData`, the individual *[scheduling constraints types](@ref ext-EMRP-det_hydro_power-sched-con)* (`EqualSchedule`, `MaxSchedule`, and `MinSchedule`), and `InvestmentData` (if `EnergyModelsInvestments` is loaded).

The following parameters are required for the PQ curve calculation.

- **`pq_power_level`**-(*`power_levels`*) is the power level of the generator or pump.
- **`pq_discharge_level`**-(*`discharge_levels`*) is the discharge level of the generator or pump.

### [Scheduling constraints](@id ext-EMRP-det_hydro_power-sched-con)

Scheduling constraints are added through the data field.
It is hence necessary that you add the chosen schedule constraint to the `additional_data` field of the input data.
The implemented types are [`EqualSchedule`](@extref EnergyModelsRenewableProducers.EqualSchedule), [`MaxSchedule`](@extref EnergyModelsRenewableProducers.MaxSchedule), and [`MinSchedule`](@extref EnergyModelsRenewableProducers.MinSchedule).
The description of the different approaches for a `ScheduleConstraint` data type are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-det_hydro_power-phil-con)*.
All types have their different field names to allow the inclusion of multiple schedule constraints to a single node.

- **`schedule_equal_resource`**, **`schedule_maximum_resource`**, and **`schedule_minimum_resource`**-(*`resource`*) is the chosen resource type for the scheduling constraints.
  It must be given by either the `resource_electricity` (`HydroPump` and `HydroGenerator` nodes) or `resource_water` (all detailed hydropower nodes).
- **`schedule_equal_value`**, **`schedule_maximum_value`**, and **`schedule_minimum_value`**-(*`value`*) is the specified value *relative* to the capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`schedule_equal_flag`**, **`schedule_maximum_flag`**, and **`schedule_minimum_flag`**-(*`flag`*) is a flag saying whether the constraints should be active in a given operational period or not.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
  !!! warning "Values"
      The flag **must** be provided as boolean.
      This implies that it must be either `true` or `false`.
- **`schedule_equal_penalty`**, **`schedule_maximum_penalty`**, and **`schedule_minimum_penalty`**-(*`penalty`*) is the penalty for violating the constraints.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).

## [[Battery nodes](@extref EnergyModelsRenewableProducers nodes-battery)](@id ext-EMRP-battery)

### [Battery](@id ext-EMRP-battery-battery)

The individual fields of a `Battery` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-battery)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `Battery`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
- **`charge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the charge capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`discharge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the discharge capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
  !!! warning "Parameter types"
      `Battery` nodes require the specification of a capacity for both the level and discharge parameters.
      Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used.
- **`battery_life_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsRenewableProducers lib-pub-add-bat_life)* to include for the lifetime calculation of battery nodes.
  They are defined in `BAT_LIFE_MAP`.\
  The currently implemented strings are
  [`InfLife`](@extref EnergyModelsRenewableProducers.InfLife) and
  [`CycleLife`](@extref EnergyModelsRenewableProducers.CycleLife).
- **`charge_capacity`**-(*`capacity`*) is the installed hydropower charge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_capacity`**-(*`capacity`*) is the installed hydropower discharge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`output`*) are the stored (input) `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).

The following parameters are optional and depend on the chosen `level_parameters_type`, `discharge_parameters_type` and `charge_parameters_type`.

- **`charge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense for charging the storage node.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`charge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the charge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage charge capacity.
- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*)
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the level capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the level capacity.
- **`discharge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit received from the storage.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense related to the discharge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage discharge capacity.

The following parameters are optional and included, if the `battery_life_type` is given as `CycleLife`.

- **`battery_life_cycles`**-(*`cycles`*) is the number of cycles the battery can be charged before its degradation is too large, and hence, requires battery stack replacement.
- **`battery_life_degradation`**-(*`degradation`*) is the allowed capacity reduction at the end of the battery lifetime.
- **`battery_life_stack_cost`**-(*`stack_cost`*) is the battery stack replacement cost.
  It results in a new battery \
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).

### [ReserveBattery](@id ext-EMRP-battery-ReserveBattery)

The individual fields of a `ReserveBattery` node are similar to a standarad `Battery` with two additional fields.
They are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-battery-fields-new)*.

- **`reserve_up`**-(*`reserve_up`*) are the upwards reserve resources corresponding to the potential of the node to *deliver* reserve electricity to the system in a given operational period.
- **`reserve_down`**-(*`reserve_down`*) are the downwards reserve resources corresponding to the potential of the node to *receive* reserve electricity from the system in a given operational period.

The specified reserve resources cannot be part of the `input` or `output` dictionaries.
