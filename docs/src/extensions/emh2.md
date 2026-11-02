# [`EnergyModelsHydrogen` input](@id ext-EMH2)

[`EnergyModelsHydrogen`](https://energymodelsx.github.io/EnergyModelsHydrogen.jl/) extends `EnergyModelsBase` with node types for hydrogen production and storage.
The extension adds support for the node types `SimpleElectrolyzer`, `Electrolyzer`, `SimpleHydrogenStorage`, `HydrogenStorage`, and `Reformer`.
The fields are described in tables with the columns and kinds explained in the *[introduction to the field reference](@ref fields-intro)*.
The additional mappings of the extension are explained in the Section *[Kinds](@ref ext-EMH2-kinds)*.

## Index

```@contents
Pages = [
    "emh2.md",
]
Depth = 2:3
```

## [Kinds](@id ext-EMH2-kinds)

The extension uses the kinds explained in the Section *[Kinds](@ref fields-shared-kinds)* of the introduction to the field reference.
It does not introduce additional kinds, but additional mappings for the kind `enum(MAP)`.

### [Mappings](@id ext-EMH2-kinds-enum)

The extension registers its node types in `NODE_MAP`, as described in the Section *[Mappings](@ref fields-shared-kinds-enum)* of the introduction to the field reference.
It introduces in addition the following mappings:

- `LOAD_MAP` for the field `load_limits_type` with the string `LoadLimits` and
- `RAMP_MAP` for the field `ramp_parameter_type` with the strings `RampBi`, `RampUp`, `RampDown`, and `RampNone`.

Both mappings are only available if `EnergyModelsHydrogen` is loaded.

## [Electrolyzer nodes](@id ext-EMH2-nodes-elec)

The individual fields of [`Electrolyzer`](@extref EnergyModelsHydrogen.Electrolyzer) and [`SimpleElectrolyzer`](@extref EnergyModelsHydrogen.SimpleElectrolyzer) nodes are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-elec)*.
The *[electrolyzer node types](@extref EnergyModelsHydrogen lib-pub-nodes-elect)* have the same fields.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `SimpleElectrolyzer` or `Electrolyzer`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `input` | `input` | Input resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `output` | `output` | Output resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `load_limits_type` | `-` | Type of the load limits given as the name of the composite type. The implemented string is [`LoadLimits`](@extref EnergyModelsHydrogen.LoadLimits), which provides a lower and an upper limit. **Kind:** `enum(LOAD_MAP)` |
| `minimum_load` | `min` of `load_limits` | Minimum load of the node as fraction of the installed capacity. The node can alternatively be turned off. **Kind:** `number` **Restrictions:** non-negative and of the same number type as `maximum_load`, that is, both values are written either as integers or with decimals. |
| `maximum_load` | `max` of `load_limits` | Maximum load of the node as fraction of the installed capacity. **Kind:** `number` **Restrictions:** larger than or equal to `minimum_load` and of the same number type. |
| `degradation_rate` | `degradation_rate` | Drop in efficiency of the electrolyzer stack due to degradation in %/1000 h. **Kind:** `number` **Restrictions:** in the range [0, 100). |
| `stack_replacement_cost` | `stack_replacement_cost` | Cost for replacing the electrolyzer stack. A stack can be replaced once in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `stack_lifetime` | `stack_lifetime` | Total operational lifetime of the electrolyzer stack. **Kind:** `number` **Restrictions:** non-negative. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded). `EmissionsData` is not supported. **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

## [Storage nodes](@id ext-EMH2-nodes-h2_storage)

The *[hydrogen storage node types](@extref EnergyModelsHydrogen lib-pub-nodes-h2_stor)* have a `charge` and a `level` capacity.
The storage parameter types of both capacities must include a capacity.
Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `charge_parameters_type` and `level_parameters_type`.
The discharge capacity is not an input, it is given by the charge capacity through the field `discharge_to_charge`.
The storage behavior and the storage capacities are described in the Section *[Storage element fields](@ref fields-shared-stor)*.

!!! note "Storage behavior"
    The hydrogen storage node types are designed for the cyclic storage behaviors `CyclicRepresentative` and `CyclicStrategic`.
    `AccumulatingEmissions` should not be used with these node types.

### [`SimpleHydrogenStorage`](@id ext-EMH2-nodes-h2_storage-SimpleHydrogenStorage)

The individual fields of a [`SimpleHydrogenStorage`](@extref EnergyModelsHydrogen.SimpleHydrogenStorage) node are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-h2_storage)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `SimpleHydrogenStorage`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `charge_parameters_type` | `-` | Storage parameter type of the `charge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `charge_capacity` | `capacity` | Installed charge capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `charge_OPEX_variable` | `opex_var` | Variable operating expense per unit charged into the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `charge_parameters_type`. |
| `charge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed charge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `charge_parameters_type`. |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed storage capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed storage capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` **Restrictions:** included in both `input` and `output`. |
| `input` | `input` | Input resources of the node with their conversion values relative to the charge capacity utilization. The conversion value of the stored resource is not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `output` | `output` | Output resources of the node. The conversion values are not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `discharge_to_charge` | `discharge_charge` | Maximum discharge rate relative to the installed charge capacity, *e.g.*, a value of 2 allows a discharge rate of twice the charge capacity. **Kind:** `number` **Restrictions:** positive. |
| `level_to_charge` | `level_charge` | Ratio between the installed level capacity and the installed charge capacity. It is used for checking the capacities or, in an investment model, as upper bound on the investments in the charge capacity. **Kind:** `number` **Restrictions:** positive and the charge capacity multiplied with the value does not exceed the level capacity in any operational period. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

### [`HydrogenStorage`](@id ext-EMH2-nodes-h2_storage-HydrogenStorage)

The individual fields of a [`HydrogenStorage`](@extref EnergyModelsHydrogen.HydrogenStorage) node are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-h2_storage)*.
A `HydrogenStorage` node calculates the electricity demand for the compression from the storage level and the pressures.
The input and output resources are hence given by the stored resource and the electricity resource and are not provided as fields.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `HydrogenStorage`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `charge_parameters_type` | `-` | Storage parameter type of the `charge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `charge_capacity` | `capacity` | Installed charge capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `charge_OPEX_variable` | `opex_var` | Variable operating expense per unit charged into the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `charge_parameters_type`. |
| `charge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed charge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `charge_parameters_type`. |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed storage capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed storage capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` |
| `resource_electricity` | `el_res` | Id of the electricity resource used for the compression. **Kind:** `id(resource)` |
| `discharge_to_charge` | `discharge_charge` | Maximum discharge rate relative to the installed charge capacity, *e.g.*, a value of 2 allows a discharge rate of twice the charge capacity. **Kind:** `number` **Restrictions:** positive. |
| `level_to_charge` | `level_charge` | Ratio between the installed level capacity and the installed charge capacity. It is used for checking the capacities or, in an investment model, as upper bound on the investments in the charge capacity. **Kind:** `number` **Restrictions:** positive and the charge capacity multiplied with the value does not exceed the level capacity in any operational period. |
| `pressure_minimum` | `p_min` | Minimum pressure in the storage. **Kind:** `number` **Restrictions:** positive and smaller than `pressure_maximum`. |
| `pressure_charge` | `p_charge` | Pressure at which hydrogen is charged into the storage. **Kind:** `number` **Restrictions:** positive and smaller than `pressure_maximum`. |
| `pressure_maximum` | `p_max` | Maximum pressure in the storage. **Kind:** `number` **Restrictions:** positive. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

!!! warning "Units for pressure"
    The unit of the pressures is not relevant, as the compression depends only on the pressure ratios.
    All three pressures must however use the same unit, *e.g.*, bar or Pa.

## [`Reformer`](@id ext-EMH2-nodes-ref)

The individual fields of a [`Reformer`](@extref EnergyModelsHydrogen.Reformer) node are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-ref)*.
A `Reformer` node includes unit commitment through the states start-up, shutdown, and offline, and optionally limits on the change of the capacity utilization.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `Reformer`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `input` | `input` | Input resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `output` | `output` | Output resources of the node with their conversion values relative to the capacity utilization. The CO₂ resource must be included if the node captures CO₂ through `CaptureEnergyEmissions`. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `load_limits_type` | `-` | Type of the load limits given as the name of the composite type. The implemented string is [`LoadLimits`](@extref EnergyModelsHydrogen.LoadLimits), which provides a lower and an upper limit. **Kind:** `enum(LOAD_MAP)` |
| `minimum_load` | `min` of `load_limits` | Minimum load of the node as fraction of the installed capacity. The node can alternatively be turned off. **Kind:** `number` **Restrictions:** non-negative and of the same number type as `maximum_load`, that is, both values are written either as integers or with decimals. |
| `maximum_load` | `max` of `load_limits` | Maximum load of the node as fraction of the installed capacity. **Kind:** `number` **Restrictions:** larger than or equal to `minimum_load` and of the same number type. |
| `commit_startup_OPEX` | `opex` of `startup` | Operating expense per unit of installed capacity and duration while the node is starting up. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `commit_startup_time` | `time` of `startup` | Minimum duration of the start-up. **Kind:** `profile` **Restrictions:** non-negative and without operational or scenario variations, that is, variations only over strategic or representative periods. |
| `commit_shutdown_OPEX` | `opex` of `shutdown` | Operating expense per unit of installed capacity and duration while the node is shutting down. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `commit_shutdown_time` | `time` of `shutdown` | Minimum duration of the shutdown. **Kind:** `profile` **Restrictions:** non-negative and without operational or scenario variations, that is, variations only over strategic or representative periods. |
| `commit_offline_OPEX` | `opex` of `offline` | Operating expense per unit of installed capacity and duration while the node is offline. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `commit_offline_time` | `time` of `offline` | Minimum duration in the offline state. **Kind:** `profile` **Restrictions:** non-negative and without operational or scenario variations, that is, variations only over strategic or representative periods. |
| `ramp_parameter_type` | `-` | Type of the ramping constraints given as the name of the composite type, as described in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen lib-pub-add-ramping)*. The implemented strings are [`RampBi`](@extref EnergyModelsHydrogen.RampBi), [`RampUp`](@extref EnergyModelsHydrogen.RampUp), [`RampDown`](@extref EnergyModelsHydrogen.RampDown), and [`RampNone`](@extref EnergyModelsHydrogen.RampNone). **Kind:** `enum(RAMP_MAP)` **Optional:** `RampNone`, that is, no ramping constraints, is used if the field is not provided. |
| `ramp_limit` | `up` and `down` of `ramp_limit` | Maximum change of the capacity utilization between two operational periods relative to the installed capacity, used for both directions. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. **Required for:** `RampBi` unless both `ramp_limit_up` and `ramp_limit_down` are provided, `RampUp` unless `ramp_limit_up` is provided, and `RampDown` unless `ramp_limit_down` is provided. |
| `ramp_limit_up` | `up` of `ramp_limit` | Maximum increase of the capacity utilization between two operational periods relative to the installed capacity. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. **Required for:** `RampUp` and, together with `ramp_limit_down`, `RampBi` if `ramp_limit` is not provided. |
| `ramp_limit_down` | `down` of `ramp_limit` | Maximum decrease of the capacity utilization between two operational periods relative to the installed capacity. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. **Required for:** `RampDown` and, together with `ramp_limit_up`, `RampBi` if `ramp_limit` is not provided. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Restrictions:** at most one emission data type. **Optional:** an empty array or a missing field results in no extension data. |

!!! warning "Specifying ramping parameters"
    For `RampBi`, the directional limits are only used if both `ramp_limit_up` and `ramp_limit_down` are provided, otherwise `ramp_limit` is used for both directions.
    For `RampUp` and `RampDown`, the directional limit is used if it is provided, otherwise `ramp_limit` is used.
