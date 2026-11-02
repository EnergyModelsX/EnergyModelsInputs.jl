# [`EnergyModelsBase` input](@id fields-emb)

[`EnergyModelsBase`](https://energymodelsx.github.io/EnergyModelsBase.jl/) is the core package of `EnergyModelsX`.
It provides a large variety of individual types that represent different technologies within an energy system.

## Index

```@contents
Pages = [
    "emb.md",
]
Depth = 2:3
```

## [Resources](@id fields-emb-resource)

Resources are defined in the file `resources.yml`.
The individual resource types are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-res-types)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the resource given as the name of the composite type. The implemented strings are [`ResourceCarrier`](@extref EnergyModelsBase.ResourceCarrier) and [`ResourceEmit`](@extref EnergyModelsBase.ResourceEmit). **Kind:** `enum(RESOURCE_MAP)` |
| `co2_intensity` | `co2_int` | CO₂ intensity of the resource, that is, the CO₂ emissions per unit of the resource when it is consumed. **Kind:** `number` |

## [Nodes](@id fields-emb-node)

The individual node types are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-nodes)*.

### [`GenAvailability`](@id fields-emb-node-GenAvailability)

`Availability` nodes are created by default by the package and do not require specific inputs.
It can however be beneficial to specify them explicitly.
This is the case when you want a specified energy system as outlined in *[Case file](@ref man-format-yaml-case)*.
The individual fields of a [`GenAvailability`](@extref EnergyModelsBase.GenAvailability) node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-availability)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `GenAvailability`. **Kind:** `enum(NODE_MAP)` |
| `resources` | `input` and `output` | Ids of the resources that can be exchanged through the availability node. **Kind:** `[id(resource)]` **Optional:** all resources of the case are used if the field is not provided. |

### [`RefSource`](@id fields-emb-node-RefSource)

The individual fields of a [`RefSource`](@extref EnergyModelsBase.RefSource) node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-source)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `RefSource`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `output` | `output` | Output resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Restrictions:** at most one emission data type. **Optional:** an empty array or a missing field results in no extension data. |

### [`RefNetworkNode`](@id fields-emb-node-RefNetworkNode)

The individual fields of a [`RefNetworkNode`](@extref EnergyModelsBase.RefNetworkNode) node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-network_node)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `RefNetworkNode`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `input` | `input` | Input resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `output` | `output` | Output resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Restrictions:** at most one emission data type. **Optional:** an empty array or a missing field results in no extension data. |

### [`RefStorage`](@id fields-emb-node-RefStorage)

The individual fields of a [`RefStorage`](@extref EnergyModelsBase.RefStorage) node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-storage)*.
A `RefStorage` node has a `charge` and a `level` capacity.
The storage parameter type of the `level` capacity must include a capacity, while the `charge` capacity can use any storage parameter type.
The storage behavior and the storage capacities are described in the Section *[Storage element fields](@ref fields-shared-stor)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `RefStorage`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type, as described in the Section *[Storage behavior](@ref fields-shared-stor-behav)*. **Kind:** `enum(STORAGEBEHAVIOR_MAP)` |
| `charge_parameters_type` | `-` | Storage parameter type of the `charge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, `StorCapOpexFixed`, and `StorOpexVar`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `charge_capacity` | `capacity` | Installed charge capacity, that is, *e.g.*, a power or mass flow. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. **Required for:** `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed` as `charge_parameters_type`. |
| `charge_OPEX_variable` | `opex_var` | Variable operating expense per unit charged into the storage. **Kind:** `profile` **Required for:** `StorCapOpex`, `StorCapOpexVar`, and `StorOpexVar` as `charge_parameters_type`. |
| `charge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed charge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `charge_parameters_type`. |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed storage capacity, that is, *e.g.*, an energy or mass. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed storage capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` **Restrictions:** included in both `input` and `output`. |
| `input` | `input` | Input resources of the node with their conversion values relative to the charge capacity utilization. The conversion value of the stored resource is not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `output` | `output` | Output resources of the node. The conversion values are not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

### [`RefSink`](@id fields-emb-node-RefSink)

The individual fields of a [`RefSink`](@extref EnergyModelsBase.RefSink) node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-sink)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `RefSink`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Demand of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `penalty_surplus` | `penalty[:surplus]` | Penalty per unit of surplus, that is, a delivery above the demand. **Kind:** `profile` **Restrictions:** the sum of `penalty_surplus` and `penalty_deficit` is non-negative in all operational periods. |
| `penalty_deficit` | `penalty[:deficit]` | Penalty per unit of deficit, that is, a delivery below the demand. **Kind:** `profile` **Restrictions:** the sum of `penalty_surplus` and `penalty_deficit` is non-negative in all operational periods. |
| `input` | `input` | Input resources of the node with their conversion values relative to the demand. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

## [Links](@id fields-emb-link)

Links are defined in the case file.
The individual link types are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-links-types)*.
The standard link type [`Direct`](@extref EnergyModelsBase.Direct) requires the following fields.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the link given as the name of the composite type. The implemented string is [`Direct`](@extref EnergyModelsBase.Direct). **Kind:** `enum(LINK_MAP)` **Restrictions:** the outputs of the `from` node and the inputs of the `to` node share at least one resource. |
| `from` | `from` | Id of the node from which the resources flow into the link. **Kind:** `id(node)` **Restrictions:** the node has outputs. |
| `to` | `to` | Id of the node to which the resources flow out of the link. **Kind:** `id(node)` **Restrictions:** the node has inputs. |
| `formulation` | `formulation` | Formulation of the link given as the name of the composite type. The implemented string is [`Linear`](@extref EnergyModelsBase.Linear). **Kind:** `enum(LINK_MAP)` |

## [Energy models](@id fields-emb-model)

The parameters of the energy model are defined in the file `global_data.yml`.
The individual energy model types are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-mod_data-types)*.
The standard operational model [`OperationalModel`](@extref EnergyModelsBase.OperationalModel) requires the following fields.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `emission_limit` | `emission_limit` | Emission limit for each resource of type `ResourceEmit` in each strategic period. **Kind:** `{id: profile}` **Restrictions:** an entry for every resource of type `ResourceEmit` and no variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `emission_price` | `emission_price` | Emission price for each resource of type `ResourceEmit` in each strategic period. **Kind:** `{id: profile}` |
| `co2_instance` | `co2_instance` | Id of the CO₂ resource. **Kind:** `id(resource)` **Optional:** the CO₂ resource must have the id `CO2` if the field is not provided. |

Other energy models may require additional or different fields.
This is then explained in the corresponding sections.

!!! warning "Specifying limits and prices"
    You **must** specify `emission_limit` and `emission_price` for all resources of type [`ResourceEmit`](@extref EnergyModelsBase.ResourceEmit).

## [Emission data](@id fields-emb-emdata)

Emission data are added to a node through the value `EmissionsData` in the field `additional_data`.
The individual emission data types are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-mod_data-data-types)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `emissions_type` | `-` | Type of the emission data given as the name of the composite type. The implemented strings are `EmissionsEnergy`, `EmissionsProcess`, `CaptureEnergyEmissions`, `CaptureProcessEmissions`, and `CaptureProcessEnergyEmissions`. **Kind:** `enum(EMISSIONSDATA_MAP)` **Restrictions:** at most one emission data type for each node. |
| `emissions_process` | `emissions` | Process emissions per unit of capacity utilization for each emission resource. **Kind:** `{id: profile}` **Required for:** `CaptureProcessEmissions` and `CaptureProcessEnergyEmissions`. It is optional for `EmissionsProcess` and `CaptureEnergyEmissions` and not used for `EmissionsEnergy`. |
| `emissions_CO2_capture` | `co2_capture` | Fraction of the CO₂ emissions that is captured. **Kind:** `number` **Restrictions:** in the range [0, 1]. **Required for:** `CaptureEnergyEmissions`, `CaptureProcessEmissions`, and `CaptureProcessEnergyEmissions`. |

The chosen emission data type determines which fields are required:

| `emissions_type` | `emissions_process` | `emissions_CO2_capture` |
| :--- | :--- | :--- |
| [`EmissionsEnergy`](@extref EnergyModelsBase.EmissionsEnergy) | no | no |
| [`EmissionsProcess`](@extref EnergyModelsBase.EmissionsProcess) | optional | no |
| [`CaptureEnergyEmissions`](@extref EnergyModelsBase.CaptureEnergyEmissions) | optional | yes |
| [`CaptureProcessEmissions`](@extref EnergyModelsBase.CaptureProcessEmissions) | yes | yes |
| [`CaptureProcessEnergyEmissions`](@extref EnergyModelsBase.CaptureProcessEnergyEmissions) | yes | yes |

If `emissions_process` is not provided for `EmissionsProcess`, an `EmissionsEnergy` is created instead.
If `emissions_process` is not provided for `CaptureEnergyEmissions`, the node has no process emissions.
