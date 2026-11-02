# [`EnergyModelsCO2` input](@id ext-EMCO2)

[`EnergyModelsCO2`](https://energymodelsx.github.io/EnergyModelsCO2.jl/) extends `EnergyModelsBase` with node types for CO₂ capture, transport, and storage.
The extension adds support for the node types `CO2Source`, `CO2Storage`, `RefNetworkNodeRetrofit`, and `CCSRetroFit` and for the emission data type `CaptureFlueGas`.
The fields are described in tables with the columns and kinds explained in the *[introduction to the field reference](@ref fields-intro)*.

## Index

```@contents
Pages = [
    "emco2.md",
]
Depth = 2:2
```

## [`CO2Source`](@id ext-EMCO2-co2_source)

The individual fields of a [`CO2Source`](@extref EnergyModelsCO2.CO2Source) node are described in more detail in the *[documentation of `EnergyModelsCO2`](@extref EnergyModelsCO2 nodes-co2_source)*.
A `CO2Source` node has the same fields as a *[`RefSource`](@ref fields-emb-node-RefSource)* node.
The difference is that a `CO2Source` allows for CO₂ as output.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `CO2Source`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `output` | `output` | Output resources of the node with their conversion values relative to the capacity utilization. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Restrictions:** at most one emission data type, which must not capture CO₂. **Optional:** an empty array or a missing field results in no extension data. |

## [`CO2Storage`](@id ext-EMCO2-co2_storage)

The individual fields of a [`CO2Storage`](@extref EnergyModelsCO2.CO2Storage) node are described in more detail in the *[documentation of `EnergyModelsCO2`](@extref EnergyModelsCO2 nodes-co2_storage)*.
A `CO2Storage` node has a `charge` and a `level` capacity.
The storage parameter types of both capacities must include a capacity.
Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `charge_parameters_type` and `level_parameters_type`.
The storage behavior and the storage capacities are described in the Section *[Storage element fields](@ref fields-shared-stor)*.
A `CO2Storage` node has no output, as the stored CO₂ cannot be withdrawn.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `CO2Storage`. **Kind:** `enum(NODE_MAP)` |
| `storage_behavior` | `-` | Storage behavior of the node given as the name of the composite type. The implemented strings are [`AccumulatingStrategic`](@extref EnergyModelsCO2.AccumulatingStrategic) and [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions). **Kind:** `enum(STORAGEBEHAVIOR_MAP)` **Restrictions:** an accumulating storage behavior, as the node has no outflow. **Optional:** `AccumulatingStrategic` is used if the field is not provided. |
| `charge_parameters_type` | `-` | Storage parameter type of the `charge` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `charge_capacity` | `capacity` | Installed charge capacity, that is, the maximum injection rate of CO₂. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `charge_OPEX_variable` | `opex_var` | Variable operating expense per unit injected into the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `charge_parameters_type`. |
| `charge_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed charge capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `charge_parameters_type`. |
| `level_parameters_type` | `-` | Storage parameter type of the `level` capacity given as the name of the composite type. The implemented strings are `StorCap`, `StorCapOpex`, `StorCapOpexVar`, and `StorCapOpexFixed`. **Kind:** `enum(STORAGEPARAMETERS_MAP)` |
| `level_capacity` | `capacity` | Installed storage capacity, that is, the mass of CO₂ that can be stored. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `level_OPEX_variable` | `opex_var` | Variable operating expense per unit stored in the storage. **Kind:** `profile` **Required for:** `StorCapOpex` and `StorCapOpexVar` as `level_parameters_type`. |
| `level_OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed storage capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. **Required for:** `StorCapOpex` and `StorCapOpexFixed` as `level_parameters_type`. |
| `resource_stored` | `stor_res` | Id of the stored resource. **Kind:** `id(resource)` **Restrictions:** a `ResourceEmit` that is included in `input`. |
| `input` | `input` | Input resources of the node with their conversion values relative to the charge capacity utilization. The conversion value of the stored resource is not considered. **Kind:** `{id: number}` **Restrictions:** non-negative values and includes the stored resource. |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

## [CO₂ retrofit nodes](@id ext-EMCO2-CCS_retrofit)

The individual fields of a [`RefNetworkNodeRetrofit`](@extref EnergyModelsCO2.RefNetworkNodeRetrofit) and [`CCSRetroFit`](@extref EnergyModelsCO2.CCSRetroFit) node are described in more detail in the *[documentation of `EnergyModelsCO2`](@extref EnergyModelsCO2 nodes-CCS_retrofit)*.
The *[retrofit node types](@extref EnergyModelsCO2 lib-pub-node-retrofit)* are used together.
A `RefNetworkNodeRetrofit` node transfers its CO₂ emissions to a CO₂ proxy resource instead of emitting them.
A `CCSRetroFit` node receives the CO₂ proxy resource and either captures or emits the CO₂.
The fields are the same for both node types.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `RefNetworkNodeRetrofit` or `CCSRetroFit`. **Kind:** `enum(NODE_MAP)` |
| `capacity` | `cap` | Installed capacity of the node in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit of capacity utilization, that is, per unit of CO₂ captured for a `CCSRetroFit` node. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `input` | `input` | Input resources of the node with their conversion values relative to the capacity utilization. The CO₂ proxy resource is not required for a `CCSRetroFit` node. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `output` | `output` | Output resources of the node with their conversion values relative to the capacity utilization. The CO₂ proxy resource is not required for a `RefNetworkNodeRetrofit` node, while the CO₂ resource must be included for a `CCSRetroFit` node. **Kind:** `{id: number}` **Restrictions:** non-negative values. |
| `resource_co2_proxy` | `co2_proxy` | Id of the proxy resource that transfers the CO₂ from the `RefNetworkNodeRetrofit` node to the `CCSRetroFit` node. **Kind:** `id(resource)` |
| `additional_data` | `data` | Extension data of the node as keys of `EXTDATA_MAP`. The implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded). **Kind:** `[string]` **Restrictions:** at most one emission data type. **Optional:** an empty array or a missing field results in no extension data. |

Both node types require emission data that capture CO₂, that is, one of the [`CaptureData`](@extref EnergyModelsBase lib-pub-mod_data-data-types) types described in the Section *[Emission data](@ref fields-emb-emdata)*.
`EnergyModelsCO2` introduces in addition the emission data type [`CaptureFlueGas`](@extref EnergyModelsCO2.CaptureFlueGas) for a `CCSRetroFit` node.
It captures only the CO₂ proxy resource, but not the energy usage related emissions and the process emissions.
It uses the following fields:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `emissions_type` | `-` | Type of the emission data given as the name of the composite type, here `CaptureFlueGas`. **Kind:** `enum(EMISSIONSDATA_MAP)` **Restrictions:** at most one emission data type for each node. |
| `emissions_process` | `emissions` | Process emissions per unit of capacity utilization for each emission resource. **Kind:** `{id: profile}` **Optional:** the node has no process emissions if the field is not provided. |
| `emissions_CO2_capture` | `co2_capture` | Fraction of the CO₂ proxy resource that is captured. **Kind:** `number` **Restrictions:** in the range [0, 1]. |
