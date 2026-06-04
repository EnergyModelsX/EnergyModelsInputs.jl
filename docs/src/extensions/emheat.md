# [[`EnergyModelsHeat`](https://energymodelsx.github.io/EnergyModelsHeat.jl/) input](@id ext-EMHeat)

The extension adds support for the resource and node types defined in `EnergyModelsHeat`: `ResourceHeat`, `DHPipe`, `HeatPump`, `ThermalEnergyStorage`, and `BoundRateTES`.
The field information for those types are given below.

## Index

```@contents
Pages = [
    "emheat.md",
]
Depth = 2:2
```

## [[ResourceHeat](@extref EnergyModelsHeat.ResourceHeat)](@id ext-EMHeat-resources-ResourceHeat)

The individual fields of a [`ResourceHeat`](@extref EnergyModelsHeat.ResourceHeat) is are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat resources-ResourceHeat)*.

- **`type`**-(*`-`*) is the used type of the `Resource` with the composite type name, here `ResourceHeat`.
- **`temperature_supply`**-(*`t_supply`*) is the the supply tempreature of the heat resource.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`temperature_return`**-(*`t_return`*) is the the return tempreature of the heat resource.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).

## [[DHPipe](@extref EnergyModelsHeat.DHPipe)](@id ext-EMHeat-links-DHPipe)

The individual fields of a [`DHPipe`](@extref EnergyModelsHeat.DHPipe) node are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat links-DHPipe)*.

- **`type`**-(*`-`*) is the used type of `Link` with the composite type name, here `DHPipe`.
- **`from`**-(*`from`*) is the id of the `Node` in which the `DHPipe` is originating.
- **`to`**-(*`from`*) is the id of the `Node` in which the `DHPipe` is ending.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`pipeline_length`**-(*`pipe_length`*) is the length of the `DHPipe` segment.
- **`pipeline_loss_factor`**-(*`pipe_loss_factor`*) is the loss factor of the `DHPipe`.
- **`temperature_ground`**-(*`t_ground`*) is the temperature of the ground.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_heat`**-(*`resource_heat`*) is id of the heat resource.
- **`formulation`**-(*`formulation`*) is chosen formulation for the link.
  They are defined in `LINK_MAP`.\
  The currently implemented string is
  [`Linear`](@extref EnergyModelsBase.Linear),
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Emission data is not allowed for this node type.\
  The currently implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded).

## [[HeatPump](@extref EnergyModelsHeat.HeatPump)](@id ext-EMHeat-nodes-HeatPump)

The individual fields of [`HeatPump`](@extref EnergyModelsHeat.HeatPump) nodes are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat nodes-HeatPump)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `HeatPump`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`minimum_load`**-(*`cap_lower_bound`*) is the minimum load at which the heat pump unit must operate.
  It cannot be turned off, if specified with a value larger than 0.
- **`temperature_source`**-(*`t_source`*) is the temperature of the source of the heat pump as specified by `resource_heat`.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`temperature_sink`**-(*`t_sink`*) is the temperature of the sink of the heat pump as specified by `output`.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`carnot_efficiency`**-(*`eff_carnot`*) is the Carnot efficiency of the process.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_heat`**-(*`input_heat`*) is the id of the input heat `Resource`.
- **`resource_driving_force`**-(*`driving_force`*) is the id of the driving force `Resource`.
  In general, the driving force corresponds to electricity.
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Emission data is not allowed for this node type.\
  The currently implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded).

## [Thermal energy storage nodes](@id ext-EMHeat-nodes-TES)

`EnergyModelsHeat` introduces two different nodes for thermal energy storage, [`ThermalEnergyStorage`](@extref EnergyModelsHeat.ThermalEnergyStorage) and [`BoundRateTES`](@extref EnergyModelsHeat.BoundRateTES).
They differ in their approach for including `charge` and `discharge` capacities.

### [[ThermalEnergyStorage](@extref EnergyModelsHeat.ThermalEnergyStorage)](@id ext-EMHeat-nodes-TES-TES)

The individual fields of a [`ThermalEnergyStorage`](@extref EnergyModelsHeat.ThermalEnergyStorage) node are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat nodes-TES)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `ThermalEnergyStorage`.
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
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the storage node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`discharge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the charge capacity of the storage node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
  !!! warning "Conditional field"
      `ThermalEnergyStorage` nodes do not require the specification of discharge parameters.
      If you do not specify the field `discharge_parameters_type`, it will assume that the discharge is unlimited wihtout any costs.
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`input`*) are the ids of the input `Resource`s and corresponding conversion values.
  The conversion value for the stored `Resource` is not considered.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
  The conversion values for all `Resource`s are not considered.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).
- **`heat_loss_factor`**-(*`heat_loss_factor`*) is the relative heat loss factor within a duration of 1 of an operational period.

!!! note "Fields for storage parameters"
    `ThermalEnergyStorage` nodes require the specification of a capacity for level parameters.
    Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `level_parameters_type`.
    Additional parameters **must** be specified depending on the chosen parameter types.
    These parameters are described in detail in the *[section on storage parameter fields](@ref man-field_info-emb-node-RefStorage-stor_par)*.

## [[BoundRateTES](@extref EnergyModelsHeat.BoundRateTES)](@id ext-EMHeat-nodes-TES-brate_TES)

The individual fields of a [`BoundRateTES`](@extref EnergyModelsHeat.BoundRateTES) node are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat nodes-TES)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `BoundRateTES`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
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
- **`heat_loss_factor`**-(*`heat_loss_factor`*) is the relative heat loss factor within a duration of 1 of an operational period.
- **`charge_to_level_capacity_ratio`**-(*`level_charge`*) is the ratio between the maximum charge rate of the storage and the storage level capacity with a unit of ``1/duration of 1 of an operational period``.
- **`discharge_to_level_capacity_ratio`**-(*`level_discharge`*) is the ratio between the maximum discharge rate of the storage and the storage level capacity with a unit of ``1/duration of 1 of an operational period``.

!!! note "Fields for storage parameters"
    `BoundRateTES` nodes require the specification of a capacity for level parameters.
    Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `level_parameters_type`.
    Additional parameters **must** be specified depending on the chosen parameter types.
    These parameters are described in detail in the *[section on storage parameter fields](@ref man-field_info-emb-node-RefStorage-stor_par)*.
