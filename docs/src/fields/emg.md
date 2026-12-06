# [`EnergyModelsGeography` input](@id fields-emg)

[`EnergyModelsGeography`](https://energymodelsx.github.io/EnergyModelsGeography.jl/) extends `EnergyModelsBase` with additional geographical information.
The additional required information is for `Area`s, `Transmission` corridors, and `TransmissionMode`s.
The case file has in this case a different structure, as outlined in the Section *[Case file with `EnergyModelsGeography`](@ref man-format-yaml-case-geo)*.

## Index

```@contents
Pages = [
    "emg.md",
]
Depth = 2:3
```

## [Availability in `EnergyModelsGeography`](@id fields-emg-GeoAvailability)

[`GeoAvailability`](@extref EnergyModelsGeography.GeoAvailability) nodes are created by default for each area and do not require specific inputs.
You must however specify the node within the `techs` of an area if you want to have a specified energy system with explicit links, as outlined in *[Case file](@ref man-format-yaml-case)*.
The individual fields of a [`GeoAvailability`](@extref EnergyModelsGeography.GeoAvailability) node are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-areas-availability)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the node given as the name of the composite type, here `GeoAvailability`. **Kind:** `enum(NODE_MAP)` |
| `resources` | `input` and `output` | Ids of the resources that can be exchanged through the availability node. **Kind:** `[id(resource)]` **Restrictions:** includes all resources exchanged with other areas through the transmission corridors of the area. **Optional:** all resources of the case are used if the field is not provided. |

## [Areas](@id fields-emg-area)

Areas are defined in the case file below the key `areas`.
The key of each area is used as its `id` and `name` if the respective fields are not provided.
The individual area types are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-areas)*.
The following fields are used by all area types:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the area given as the name of the composite type. The implemented strings are [`RefArea`](@extref EnergyModelsGeography.RefArea) and [`LimitedExchangeArea`](@extref EnergyModelsGeography.LimitedExchangeArea). **Kind:** `enum(AREA_MAP)` |
| `id` | `id` | Identifier of the area. **Kind:** `string` **Optional:** the key of the area in the case file is used if the field is not provided. |
| `name` | `name` | Name of the area. **Kind:** `string` **Optional:** the key of the area in the case file is used if the field is not provided. |
| `longitude` | `lon` | Longitudinal position of the area in degrees. **Kind:** `number` |
| `latitude` | `lat` | Latitudinal position of the area in degrees. **Kind:** `number` |
| `techs` | `-` | Nodes of the area with the fields of the respective node types. All nodes of the area must be provided here. **Kind:** `{id: element}` **Restrictions:** an area without nodes must be connected to a transmission corridor, as its availability node requires resources. **Optional:** the area has only an availability node with the resources of its transmission corridors if the field is not provided. |
| `links` | `-` | Links of the area with the fields of the respective link types. **Kind:** `{id: element}` **Optional:** nodes without specified links are connected through the availability node of the area. |

A [`LimitedExchangeArea`](@extref EnergyModelsGeography.LimitedExchangeArea) requires in addition the following field:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `exchange_limit` | `limit` | Maximum export of each resource from the area in each operational period. **Kind:** `{id: profile}` |

## [Transmission corridor](@id fields-emg-transmission)

Transmission corridors are defined in the case file below the key `transmissions`.
The individual fields of a `Transmission` corridor are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-trans_corr)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `from` | `from` | Area from which the resources are transported. **Kind:** `name(area)` |
| `to` | `to` | Area to which the resources are transported. **Kind:** `name(area)` |
| `modes` | `modes` | Transmission modes of the corridor with the fields of the respective transmission mode types, as described in the Section *[TransmissionMode](@ref fields-emg-tm)*. **Kind:** `{id: element}` |

## [Transmission modes](@id fields-emg-tm)

Transmission modes are defined within the field `modes` of a transmission corridor.
The individual transmission mode types are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-trans_mode)*.
The id of a transmission mode in the created case is given by `<from>_<to>-<name>` using the fields `from` and `to` of the corridor and the field `name` of the transmission mode.

!!! tip "Distance dependent fields"
    Some fields of a `TransmissionMode` depend in practice on the distance between the two areas of the corridor.
    While `EnergyModelsGeography` does not include the distance in the calculation of these fields, `EnergyModelsInputs` allows you to specify whether the provided values are absolute or relative to the distance.
    The affected fields are the `loss` as well as the investment fields `invest_capacity_CAPEX` and `invest_capacity_CAPEX_offset`, as outlined for `EnergyModelsInvestments` in the Section *[Investment data for single capacities](@ref fields-emi-invdata-single)*.
    The affected fields cannot be provided as a dictionary or as a string pointing to a CSV file, as they are multiplied with the distance factor.
    The following fields control the calculation and can be added to all transmission mode types:

    | Field | Parameter | Description |
    | :--- | :--- | :--- |
    | `cost_loss_type` | `-` | Specifies whether the affected fields are `absolute` and independent of the distance or `relative` to the distance with a unit `x/km` in which `x` stands for the unit of the field. **Kind:** `string` **Restrictions:** `absolute` or `relative`, other values result in a warning and the use of the distance between the areas calculated from their coordinates. **Optional:** the values are absolute if the field is not provided. |
    | `distance` | `-` | Distance used for scaling the affected fields in the case of `relative`. It allows you to use other units than `x/km`. **Kind:** `number` **Optional:** the distance between the two areas calculated from their coordinates in km is used if the field is not provided. |

### [`RefDynamic` and `RefStatic`](@id fields-emg-tm-dynamic_static)

The individual fields of a [`RefDynamic`](@extref EnergyModelsGeography.RefDynamic) and [`RefStatic`](@extref EnergyModelsGeography.RefStatic) transmission mode are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-trans_mode)*.
The fields are the same for both transmission mode types.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the transmission mode given as the name of the composite type, here `RefDynamic` or `RefStatic`. **Kind:** `enum(TRANSMODE_MAP)` |
| `name` | `id` | Name of the transmission mode used in the id of the created transmission mode. **Kind:** `string` |
| `resource` | `resource` | Id of the transported resource. **Kind:** `id(resource)` |
| `capacity` | `trans_cap` | Installed capacity of the transmission mode in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `loss` | `trans_loss` | Loss of the transported resource during transmission as a ratio of the inlet flow. It is either absolute or relative to the distance, depending on the field `cost_loss_type`. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit transported. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `directions` | `directions` | Number of directions in which the resource can be transported, 1 for unidirectional (A→B) or 2 for bidirectional (A↔B). **Kind:** `integer` **Restrictions:** 1 or 2. |
| `additional_data` | `data` | Extension data of the transmission mode as keys of `EXTDATA_MAP`. The implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded). `EmissionsData` is not supported. **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

### [`PipeSimple` and `PipeLinepackSimple`](@id fields-emg-tm-pipe)

The individual fields of a [`PipeSimple`](@extref EnergyModelsGeography.PipeSimple) and [`PipeLinepackSimple`](@extref EnergyModelsGeography.PipeLinepackSimple) transmission mode are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-trans_mode)*.
Pipeline transmission modes are unidirectional.
The following fields are used by both transmission mode types:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `type` | `-` | Type of the transmission mode given as the name of the composite type, here `PipeSimple` or `PipeLinepackSimple`. **Kind:** `enum(TRANSMODE_MAP)` |
| `name` | `id` | Name of the transmission mode used in the id of the created transmission mode. **Kind:** `string` |
| `inlet` | `inlet` | Id of the resource going into the transmission mode. **Kind:** `id(resource)` |
| `outlet` | `outlet` | Id of the resource going out of the transmission mode. **Kind:** `id(resource)` |
| `consuming` | `consuming` | Id of the resource consumed by operating the transmission mode. **Kind:** `id(resource)` |
| `consumption_rate` | `consumption_rate` | Rate at which the resource `consuming` is consumed as a ratio of the inlet flow. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `capacity` | `trans_cap` | Installed capacity of the transmission mode in each operational period. **Kind:** `profile` **Restrictions:** non-negative in all operational periods. |
| `loss` | `trans_loss` | Loss of the transported resource during transmission as a ratio of the inlet flow. It is either absolute or relative to the distance, depending on the field `cost_loss_type`. **Kind:** `profile` **Restrictions:** in the range [0, 1] in all operational periods. |
| `OPEX_variable` | `opex_var` | Variable operating expense per unit transported. **Kind:** `profile` |
| `OPEX_fixed` | `opex_fixed` | Fixed operating expense per unit of installed capacity in each strategic period. **Kind:** `profile` **Restrictions:** non-negative in all strategic periods and without variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `additional_data` | `data` | Extension data of the transmission mode as keys of `EXTDATA_MAP`. The implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded). `EmissionsData` is not supported. **Kind:** `[string]` **Optional:** an empty array or a missing field results in no extension data. |

A [`PipeLinepackSimple`](@extref EnergyModelsGeography.PipeLinepackSimple) requires in addition the following field:

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `energy_share` | `energy_share` | Storage capacity of the linepack relative to the capacity of the pipeline. **Kind:** `number` **Restrictions:** non-negative. |
