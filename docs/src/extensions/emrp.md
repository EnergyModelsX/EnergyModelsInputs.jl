# [`EnergyModelsRenewableProducers` input](@id ext-EMRP)

[`EnergyModelsRenewableProducers`](https://energymodelsx.github.io/EnergyModelsRenewableProducers.jl/) extends `EnergyModelsBase` with node types for renewable power generation, hydropower, and batteries.
The extension adds support for the node types `NonDisRES`, `HydroStor`, `PumpedHydroStor`, `HydroReservoir`, `HydroGate`, `HydroGenerator`, `HydroPump`, `Battery`, and `ReserveBattery` and for the scheduling constraints `EqualSchedule`, `MaxSchedule`, and `MinSchedule`.
The fields are described in tables with the columns and kinds explained in the *[introduction to the field reference](@ref fields-intro)*.
The additional kinds and mappings of the extension are explained in the Section *[Kinds](@ref ext-EMRP-kinds)*.

## Index

```@contents
Pages = [
    "emrp.md",
]
Depth = 2:3
```

## [Kinds](@id ext-EMRP-kinds)

The extension uses the kinds explained in the Section *[Kinds](@ref fields-shared-kinds)* of the introduction to the field reference and in addition the following kind:

| Kind | Accepted YAML value | Resulting Julia value |
| :--- | :--- | :--- |
| `[number]` | An array of numbers | A `Vector{<:Real}` |

### [Arrays of numbers](@id ext-EMRP-kinds-array)

An array of numbers is used for the points of a PQ curve.
It is not converted to a `TimeProfile`, that is, the values do not refer to periods of the time structure.
The fields `pq_power_level` and `pq_discharge_level` must have the same number of values, as each pair of values describes one point of the curve.

### [Mappings](@id ext-EMRP-kinds-enum)

The extension registers its node types in `NODE_MAP` and the scheduling constraints `EqualSchedule`, `MaxSchedule`, and `MinSchedule` in `EXTDATA_MAP`, as described in the Section *[Mappings](@ref fields-shared-kinds-enum)* of the introduction to the field reference.
It introduces in addition the following mappings:

- `PQ_MAP` for the field `pq_type` with the string `PqPoints` and
- `BAT_LIFE_MAP` for the field `battery_life_type` with the strings `InfLife` and `CycleLife`.

Both mappings are only available if `EnergyModelsRenewableProducers` is loaded.

## [Non-dispatchable renewable energy sources](@id ext-EMRP-NonDisRES)

The individual fields of a [`NonDisRES`](@extref EnergyModelsRenewableProducers.NonDisRES) node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-nondisres)*.
A `NonDisRES` node has the fields of a *[`RefSource`](@ref fields-emb-node-RefSource)* node and in addition a capacity factor profile.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `NonDisRES`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `profile` | `profile` | Capacity factor, that is, the maximum production in each operational period as fraction of the installed capacity. It is in general provided as a CSV file to represent the variations of the renewable resource. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `output` | `output` | Output resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Restrictions:** at most one emission data type. **Optional:** an empty array or a missing field results in no extension data. |

## [Simple hydropower nodes](@id ext-EMRP-hydro_power)

The *[simple hydropower node types](@extref EnergyModelsRenewableProducers nodes-hydro_power)* represent a reservoir with a water inflow from outside the model, an initial level, and a minimum level.
The stored resource is in general an energy equivalent of the stored water.
The storage behavior and the storage capacities are described in the Section *[Storage element fields](@ref fields-shared-stor)*.

!!! note "Storage behavior"
    The hydropower storage node types are designed for the cyclic storage behaviors `CyclicRepresentative` and `CyclicStrategic`.
    `AccumulatingEmissions` should not be used with these node types.

### [`HydroStor`](@id ext-EMRP-hydro_power-HydroStor)

The individual fields of a [`HydroStor`](@extref EnergyModelsRenewableProducers.HydroStor) node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-hydro_power)*.
A `HydroStor` node is a regulated hydropower plant without pumping.
It has a `level` and a `discharge` capacity, whose storage parameter types must include a capacity.
Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `level_parameters_type` and `discharge_parameters_type`.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `HydroStor`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed reservoir capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the reservoir. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed reservoir capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `discharge_parameters_type` | `-` | Storage parameter type of the `discharge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `discharge_capacity` | `capacity` | Installed discharge capacity, that is, the generation capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `discharge_OPEX_variable` | `opex_var` | Variable operating expense per unit discharged from the reservoir. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `discharge_parameters_type`. |
| `discharge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed discharge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `discharge_parameters_type`. |
| `level_initial` | `level_init` | Reservoir level at the beginning of each strategic period. **Kind:** `profile` **Restrictions:** non-negative and at most the level capacity in all operational periods. Together with `level_inflow`, it must reach the minimum level in the first operational period of each strategic period. |
| `level_inflow` | `level_inflow` | Water inflow into the reservoir in each operational period, *e.g.*, from rivers or precipitation. **Kind:** `profile` |
| `level_min` | `level_min` | Minimum reservoir level in each operational period as fraction of the installed level capacity, *e.g.*, imposed by regulations. The minimum level cannot be violated. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` **Restrictions:** a `ResourceCarrier` that is included in both `input` and `output`. |
| `input` | `input` | Input resources of the node with their conversion values. **Kind:** `{id: number}` **Restrictions:** values in the range [0, 1] and includes the stored resource. |
| `output` | `output` | Output resource of the node with its conversion value. **Kind:** `{id: number}` **Restrictions:** only the stored resource with a value in the range [0, 1]. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

### [`PumpedHydroStor`](@id ext-EMRP-hydro_power-PumpedHydroStor)

The individual fields of a [`PumpedHydroStor`](@extref EnergyModelsRenewableProducers.PumpedHydroStor) node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-hydro_power)*.
A `PumpedHydroStor` node is a regulated hydropower plant with pumping.
It has a `charge`, a `level`, and a `discharge` capacity, whose storage parameter types must include a capacity.
Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `charge_parameters_type`, `level_parameters_type`, and `discharge_parameters_type`.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `PumpedHydroStor`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `charge_parameters_type` | `-` | Storage parameter type of the `charge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `charge_capacity` | `capacity` | Installed charge capacity, that is, the pumping capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `charge_OPEX_variable` | `opex_var` | Variable operating expense per unit pumped into the reservoir. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `charge_parameters_type`. |
| `charge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed charge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `charge_parameters_type`. |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed reservoir capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the reservoir. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed reservoir capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `discharge_parameters_type` | `-` | Storage parameter type of the `discharge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `discharge_capacity` | `capacity` | Installed discharge capacity, that is, the generation capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `discharge_OPEX_variable` | `opex_var` | Variable operating expense per unit discharged from the reservoir. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `discharge_parameters_type`. |
| `discharge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed discharge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `discharge_parameters_type`. |
| `level_initial` | `level_init` | Reservoir level at the beginning of each strategic period. **Kind:** `profile` **Restrictions:** non-negative and at most the level capacity in all operational periods. Together with `level_inflow`, it must reach the minimum level in the first operational period of each strategic period. |
| `level_inflow` | `level_inflow` | Water inflow into the reservoir in each operational period, *e.g.*, from rivers or precipitation. **Kind:** `profile` |
| `level_min` | `level_min` | Minimum reservoir level in each operational period as fraction of the installed level capacity, *e.g.*, imposed by regulations. The minimum level cannot be violated. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` **Restrictions:** a `ResourceCarrier` that is included in both `input` and `output`. |
| `input` | `input` | Input resources of the node with their conversion values relative to the pumping. **Kind:** `{id: number}` **Restrictions:** values in the range [0, 1] and includes the stored resource. |
| `output` | `output` | Output resource of the node with its conversion value. **Kind:** `{id: number}` **Restrictions:** only the stored resource with a value in the range [0, 1]. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

## [Detailed hydropower nodes](@id ext-EMRP-det_hydro_power)

The *[detailed hydropower node types](@extref EnergyModelsRenewableProducers nodes-det_hydro_power)* represent a watercourse through reservoirs, gates, generators, and pumps connected by links.
The water is represented by a separate water resource, while generators and pumps convert between water and electricity.
All node types can include *[scheduling constraints](@ref ext-EMRP-det_hydro_power-sched-con)*.

### [`HydroReservoir`](@id ext-EMRP-det_hydro_power-HydroReservoir)

The individual fields of a [`HydroReservoir`](@extref EnergyModelsRenewableProducers.HydroReservoir) node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-det_hydro_power-reservoir)*.
A `HydroReservoir` node has only a `level` capacity, that is, the reservoir volume.
Its storage parameter type must include a capacity.
The stored water resource is both input and output of the node, so that there are no fields `input` and `output`.
The storage behavior and the storage capacities are described in the Section *[Storage element fields](@ref fields-shared-stor)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `HydroReservoir`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. The node type is designed for the cyclic storage behaviors. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `level_parameters_type` | `-` | Storage parameter type of the reservoir volume given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` of `vol` | Installed reservoir volume. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` of `vol` | Variable operating expense per unit of water stored in the reservoir. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` of `vol` | Fixed operating expense per unit of installed reservoir volume in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `level_inflow` | `vol_inflow` | Water inflow into the reservoir in each operational period, *e.g.*, from rivers or precipitation. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `resource_stored` | `stor_res` | Id of the stored water resource. **Kind:** `id(resource)` **Restrictions:** a `ResourceCarrier`. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EqualSchedule`, `MaxSchedule`, `MinSchedule`, and `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

### [`HydroGate`](@id ext-EMRP-det_hydro_power-HydroGate)

The individual fields of a [`HydroGate`](@extref EnergyModelsRenewableProducers.HydroGate) node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-det_hydro_power-gate)*.
A `HydroGate` node controls the discharge of water from a reservoir without generating electricity.
The water resource is both input and output of the node, so that there are no fields `input` and `output`.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `HydroGate`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed discharge capacity of the gate in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of discharged water. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `resource_water` | `resource` | Id of the water resource. **Kind:** `id(resource)` **Restrictions:** a `ResourceCarrier`. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EmissionsData`, `EqualSchedule`, `MaxSchedule`, `MinSchedule`, and `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Restrictions:** at most one emission data type. **Optional:** an empty array or a missing field results in no extension data. |

### [`HydroGenerator` and `HydroPump`](@id ext-EMRP-det_hydro_power-HydroGenerator_HydroPump)

The individual fields of a [`HydroGenerator`](@extref EnergyModelsRenewableProducers.HydroGenerator) and [`HydroPump`](@extref EnergyModelsRenewableProducers.HydroPump) node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-det_hydro_power)*.
A `HydroGenerator` node converts water into electricity, while a `HydroPump` node converts electricity into pumped water.
The relationship between the power (*P*) and the water flow (*Q*) is given by a PQ curve.
The fields are the same for both node types.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `HydroGenerator` or `HydroPump`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `pq_type` | `-` | Type of the PQ curve given as the name of the composite type. The implemented string is [`PqPoints`](@extref EnergyModelsRenewableProducers.PqPoints). **Kind:** `enum(PQ_MAP)` |
| `pq_power_level` | `power_levels` of `pq_curve` | Power values of the points of the PQ curve. **Kind:** `[number]` **Restrictions:** the same number of values as `pq_discharge_level`, starting at 0 and increasing. |
| `pq_discharge_level` | `discharge_levels` of `pq_curve` | Water flow values of the points of the PQ curve. **Kind:** `[number]` **Restrictions:** the same number of values as `pq_power_level`, starting at 0 and increasing. Either the power or the water flow values end at 1. The curve is concave for a `HydroGenerator` and convex for a `HydroPump`. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `resource_electricity` | `electricity_resource` | Id of the electricity resource. **Kind:** `id(resource)` |
| `resource_water` | `water_resource` | Id of the water resource. **Kind:** `id(resource)` |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EmissionsData`, `EqualSchedule`, `MaxSchedule`, `MinSchedule`, and `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Restrictions:** at most one emission data type. **Optional:** an empty array or a missing field results in no extension data. |

### [Scheduling constraints](@id ext-EMRP-det_hydro_power-sched-con)

Scheduling constraints are added to a node through the values `EqualSchedule`, `MaxSchedule`, or `MinSchedule` in the field `additional_data`.
The *[scheduling constraint types](@extref EnergyModelsRenewableProducers lib-int-types-con)* fix, limit from above, or limit from below the flow of a resource of the node relative to its capacity.
The approaches are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-det_hydro_power-phil-con)*.
Each type uses its own field names, so that a node can include several scheduling constraints.
The fields are given for each type with the placeholder `<sched>`, that is `equal` for [`EqualSchedule`](@extref EnergyModelsRenewableProducers.EqualSchedule), `maximum` for [`MaxSchedule`](@extref EnergyModelsRenewableProducers.MaxSchedule), and `minimum` for [`MinSchedule`](@extref EnergyModelsRenewableProducers.MinSchedule):

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `schedule_<sched>_resource` | `resource` | Id of the resource to which the constraint applies. **Kind:** `id(resource)` **Restrictions:** the water resource (`resource_water`) or, for `HydroGenerator` and `HydroPump` nodes, the electricity resource (`resource_electricity`). |
| `schedule_<sched>_value` | `value` | Value of the constraint relative to the installed capacity. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. |
| `schedule_<sched>_flag` | `flag` | Flag indicating whether the constraint is active in an operational period. **Kind:** `profile` **Restrictions:** the values `true` or `false`. |
| `schedule_<sched>_penalty` | `penalty` | Penalty per unit of violation of the constraint. An infinite penalty results in a hard constraint. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |

## [Battery nodes](@id ext-EMRP-battery)

The *[battery node types](@extref EnergyModelsRenewableProducers nodes-battery)* have a `charge`, a `level`, and a `discharge` capacity, whose storage parameter types must include a capacity.
Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `charge_parameters_type`, `level_parameters_type`, and `discharge_parameters_type`.
In contrast to a `RefStorage` node, the charge and discharge efficiencies are given through the conversion values of `input` and `output`.
The battery degradation can be included through the *[battery life type](@extref EnergyModelsRenewableProducers lib-pub-add-bat_life)*.
The storage behavior and the storage capacities are described in the Section *[Storage element fields](@ref fields-shared-stor)*.

!!! note "Storage behavior"
    The battery node types are designed for the cyclic storage behaviors `CyclicRepresentative` and `CyclicStrategic`.
    `AccumulatingEmissions` should not be used with these node types.

### [`Battery`](@id ext-EMRP-battery-battery)

The individual fields of a [`Battery`](@extref EnergyModelsRenewableProducers.Battery) node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-battery)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `Battery`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `charge_parameters_type` | `-` | Storage parameter type of the `charge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `charge_capacity` | `capacity` | Installed charge capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `charge_OPEX_variable` | `opex_var` | Variable operating expense per unit charged into the battery. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `charge_parameters_type`. |
| `charge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed charge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `charge_parameters_type`. |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed storage capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the battery. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed storage capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `discharge_parameters_type` | `-` | Storage parameter type of the `discharge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `discharge_capacity` | `capacity` | Installed discharge capacity. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `discharge_OPEX_variable` | `opex_var` | Variable operating expense per unit discharged from the battery. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `discharge_parameters_type`. |
| `discharge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed discharge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `discharge_parameters_type`. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` **Restrictions:** a `ResourceCarrier` that is included in both `input` and `output`. |
| `input` | `input` | Input resources of the node with the charge efficiency as conversion value. **Kind:** `{id: number}` **Restrictions:** values in the range [0, 1] and includes the stored resource. |
| `output` | `output` | Output resources of the node with the discharge efficiency as conversion value. **Kind:** `{id: number}` **Restrictions:** values in the range [0, 1] and includes the stored resource. |
| `battery_life_type` | `-` | Type of the battery life given as the name of the composite type. The implemented strings are [`InfLife`](@extref EnergyModelsRenewableProducers.InfLife), that is, no degradation, and [`CycleLife`](@extref EnergyModelsRenewableProducers.CycleLife). **Kind:** `enum(BAT_LIFE_MAP)` |
| `battery_life_cycles` | `cycles` of `battery_life` | Number of cycles the battery can tolerate before the battery stack must be replaced. **Kind:** `integer` **Restrictions:** positive. **Required for:** `CycleLife` as `battery_life_type`. |
| `battery_life_degradation` | `degradation` of `battery_life` | Allowed reduction of the capacity at the end of the battery life as fraction of the installed capacity. **Kind:** `number` **Restrictions:** in the range (0, 1]. **Required for:** `CycleLife` as `battery_life_type`. |
| `battery_life_stack_cost` | `stack_cost` of `battery_life` | Cost for replacing the battery stack relative to the installed capacity. **Kind:** `profile` **Restrictions:** positive in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `CycleLife` as `battery_life_type`. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

### [`ReserveBattery`](@id ext-EMRP-battery-ReserveBattery)

The individual fields of a [`ReserveBattery`](@extref EnergyModelsRenewableProducers.ReserveBattery) node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-battery-fields-new)*.
A `ReserveBattery` node can in addition provide reserves to the system.
It has the same fields as a *[`Battery`](@ref ext-EMRP-battery-battery)* node with the value `ReserveBattery` in the field `type`.
It requires in addition the following fields:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `reserve_up` | `reserve_up` | Ids of the upward reserve resources, that is, the potential of the node to deliver electricity to the system in an operational period. **Kind:** `[id(resource)]` **Restrictions:** `ResourceCarrier`s that are not included in `input` or `output`. |
| `reserve_down` | `reserve_down` | Ids of the downward reserve resources, that is, the potential of the node to receive electricity from the system in an operational period. **Kind:** `[id(resource)]` **Restrictions:** `ResourceCarrier`s that are not included in `input` or `output`. |
