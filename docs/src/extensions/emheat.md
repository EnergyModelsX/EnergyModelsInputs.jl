# [`EnergyModelsHeat` input](@id ext-EMHeat)

[`EnergyModelsHeat`](https://energymodelsx.github.io/EnergyModelsHeat.jl/) extends `EnergyModelsBase` with resource, link, and node types for heat supply and district heating.
The extension adds support for the resource type `ResourceHeat`, the link type `DHPipe`, and the node types `HeatPump`, `ThermalEnergyStorage`, and `BoundRateTES`.
The fields are described in tables with the columns and kinds explained in the *[introduction to the field reference](@ref fields-intro)*.

## Index

```@contents
Pages = [
    "emheat.md",
]
Depth = 2:2
```

## [`ResourceHeat`](@id ext-EMHeat-resources-ResourceHeat)

Resources are defined in the file `resources.yml`.
The individual fields of a [`ResourceHeat`](@extref EnergyModelsHeat.ResourceHeat) are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat resources-ResourceHeat)*.
A `ResourceHeat` has no CO₂ intensity.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the resource given as the name of the composite type, here `ResourceHeat`. **Kind:** `enum(RESOURCE_MAP)` |
| `temperature_supply` | `t_supply` | Supply temperature of the heat in °C. **Kind:** `profile` |
| `temperature_return` | `t_return` | Return temperature of the heat in °C. **Kind:** `profile` |

## [`DHPipe`](@id ext-EMHeat-links-DHPipe)

Links are defined in the case file.
The individual fields of a [`DHPipe`](@extref EnergyModelsHeat.DHPipe) link are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat links-DHPipe)*.
A `DHPipe` transports heat between two nodes and includes heat losses depending on the length of the pipe and the ground temperature.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the link given as the name of the composite type, here `DHPipe`. **Kind:** `enum(LINK_MAP)` |
| `from` | `from` | Id of the node from which the heat flows into the link. **Kind:** `id(node)` |
| `to` | `to` | Id of the node to which the heat flows out of the link. **Kind:** `id(node)` |
| `capacity` | `cap` | Heat transport capacity of the pipe in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `pipeline_length` | `pipe_length` | Length of the pipe in m. **Kind:** `number` **Restrictions:** non-negative. |
| `pipeline_loss_factor` | `pipe_loss_factor` | Heat loss factor of the pipe in W m⁻¹ K⁻¹. **Kind:** `number` **Restrictions:** non-negative. |
| `temperature_ground` | `t_ground` | Temperature of the ground in °C. **Kind:** `profile` |
| `resource_heat` | `resource_heat` | Id of the transported heat resource. **Kind:** `id(resource)` **Restrictions:** a `ResourceHeat`. |
| `formulation` | `formulation` | Formulation of the link given as the name of the composite type. The implemented string is [`Linear`](@extref EnergyModelsBase.Linear). **Kind:** `enum(LINK_MAP)` |
| `additional_data` | `data` | Extension data of the link as keys of `EXTDATA_MAP`. The implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded). `EmissionsData` is not supported. **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

## [`HeatPump`](@id ext-EMHeat-nodes-HeatPump)

The individual fields of a [`HeatPump`](@extref EnergyModelsHeat.HeatPump) node are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat nodes-HeatPump)*.
A `HeatPump` node calculates its coefficient of performance from the source and sink temperatures and the Carnot efficiency.
The input resources are hence given by the fields `resource_heat` and `resource_driving_force` and not through a field `input`.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `HeatPump`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed heating capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `minimum_load` | `cap_lower_bound` | Minimum load of the node as fraction of the installed capacity. The node cannot be turned off if the value is larger than 0. **Kind:** `number` **Restrictions:** in the range [0, 1]. |
| `temperature_source` | `t_source` | Temperature of the heat source, that is, of the resource `resource_heat`, in °C. **Kind:** `profile` |
| `temperature_sink` | `t_sink` | Temperature of the heat sink, that is, of the output heat, in °C. **Kind:** `profile` **Restrictions:** larger than or equal to `temperature_source` in all operational periods. |
| `carnot_efficiency` | `eff_carnot` | Carnot efficiency, that is, the ratio between the real and the Carnot coefficient of performance. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. |
| `resource_heat` | `input_heat` | Id of the low temperature heat input resource. **Kind:** `id(resource)` |
| `resource_driving_force` | `driving_force` | Id of the driving force resource, *e.g.*, electricity. **Kind:** `id(resource)` |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `output` | `output` | Output resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded). `EmissionsData` is not supported. **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

## [Thermal energy storage nodes](@id ext-EMHeat-nodes-TES)

`EnergyModelsHeat` introduces two node types for thermal energy storage, [`ThermalEnergyStorage`](@extref EnergyModelsHeat.ThermalEnergyStorage) and [`BoundRateTES`](@extref EnergyModelsHeat.BoundRateTES).
They differ in their approach for including `charge` and `discharge` capacities.
Both node types include heat losses relative to the storage level.
The storage behavior and the storage capacities are described in the Section *[Storage element fields](@ref fields-shared-stor)*.

!!! note "Storage behavior"
    The thermal energy storage node types are designed for the cyclic storage behaviors.
    `AccumulatingEmissions` should not be used with these node types.
    `CyclicStrategic` results in a wrong calculation of the heat losses in combination with representative periods, use instead `CyclicRepresentative`.

### [`ThermalEnergyStorage`](@id ext-EMHeat-nodes-TES-TES)

The individual fields of a [`ThermalEnergyStorage`](@extref EnergyModelsHeat.ThermalEnergyStorage) node are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat nodes-TES)*.
A `ThermalEnergyStorage` node has a `charge`, a `level`, and a `discharge` capacity.
The storage parameter type of the `level` capacity must include a capacity, while the `charge` and `discharge` capacities can use any storage parameter type.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `ThermalEnergyStorage`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `charge_parameters_type` | `-` | Storage parameter type of the `charge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, `StorCapOpexFixed`, and `StorOpexVar`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `charge_capacity` | `capacity` | Installed charge capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. **Required for:** `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed` as `charge_parameters_type`. |
| `charge_OPEX_variable` | `opex_var` | Variable operating expense per unit charged into the storage. **Kind:** `profile` **Required for:** `StorCapOpex`, `StorCapOpexVar`, and `StorOpexVar` as `charge_parameters_type`. |
| `charge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed charge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `charge_parameters_type`. |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed storage capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed storage capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `discharge_parameters_type` | `-` | Storage parameter type of the `discharge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, `StorCapOpexFixed`, and `StorOpexVar`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` **Optional:** the discharge is unlimited and without costs if the field is not provided. |
| `discharge_capacity` | `capacity` | Installed discharge capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. **Required for:** `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed` as `discharge_parameters_type`. |
| `discharge_OPEX_variable` | `opex_var` | Variable operating expense per unit discharged from the storage. **Kind:** `profile` **Required for:** `StorCapOpex`, `StorCapOpexVar`, and `StorOpexVar` as `discharge_parameters_type`. |
| `discharge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed discharge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `discharge_parameters_type`. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` **Restrictions:** included in both `input` and `output`. |
| `heat_loss_factor` | `heat_loss_factor` | Heat loss relative to the storage level within a duration of 1 of an operational period. **Kind:** `number` **Restrictions:** in the range [0, 1]. |
| `input` | `input` | Input resources of the node with their conversion values relative to the charge capacity utilization. The conversion value of the stored resource is not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `output` | `output` | Output resources of the node. The conversion values are not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

### [`BoundRateTES`](@id ext-EMHeat-nodes-TES-brate_TES)

The individual fields of a [`BoundRateTES`](@extref EnergyModelsHeat.BoundRateTES) node are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat nodes-TES)*.
A `BoundRateTES` node has only a `level` capacity.
Its storage parameter type must include a capacity.
The maximum charge and discharge rates are given relative to the installed level capacity.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `BoundRateTES`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed storage capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed storage capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` **Restrictions:** included in both `input` and `output`. |
| `heat_loss_factor` | `heat_loss_factor` | Heat loss relative to the storage level within a duration of 1 of an operational period. **Kind:** `number` **Restrictions:** in the range [0, 1]. |
| `charge_to_level_capacity_ratio` | `level_charge` | Ratio between the maximum charge rate and the installed level capacity with the unit 1/duration of 1 of an operational period. **Kind:** `number` **Restrictions:** non-negative. |
| `discharge_to_level_capacity_ratio` | `level_discharge` | Ratio between the maximum discharge rate and the installed level capacity with the unit 1/duration of 1 of an operational period. **Kind:** `number` **Restrictions:** non-negative. |
| `input` | `input` | Input resources of the node with their conversion values relative to the charge rate. The conversion value of the stored resource is not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `output` | `output` | Output resources of the node. The conversion values are not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |
