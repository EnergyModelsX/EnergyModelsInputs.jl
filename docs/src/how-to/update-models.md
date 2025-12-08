# [Update your model to the latest versions](@id how_to-update)

`EnergyModelsInouts` is still in a pre-release version.
Hence, there are frequently breaking changes occuring, although we plan to keep backwards compatibility.
This document is designed to provide users with information regarding how they have to adjust their models to keep compatibility to the latest changes.

## [Adjustments from 0.6.x](@id how_to-update-06)

### [Resource naming](@id how_to-update-06-case)

Starting from version 0.7.0, we introduced a unified approach for naming resources in the input sheets.
The new names for all resource fields is starting now with `resource_` to highlight that the input must be one of the specified resources in the `resources.yml` file.
The following resources were renamed

| Old name | New name | Package |
| :------- | :------- | :------ |
| `stored_resource` | `resource_stored` | `EnergyModelsBase` (all storage utilization) |
| `water_resource` | `resource_water` | `EnergyModelsRenewableProducers` |
| `electricity_resource` | `resource_electricity` | `EnergyModelsRenewableProducers` and `EnergyModelsHyderogen` |
| `co2_proxy_resource` | `resource_co2_proxy` | `EnergyModelsCO2` |
| `heat_resource` | `resource_heat` | `EnergyModelsHeat` |
| `driving_force_resource` | `resource_driving_force` | `EnergyModelsHeat` |

In practice, you can replace in your input files all used values through the replace all functionality (`CRTL+SHIFT+H` on Windows, `CMD+SHIFT+H` on Mac).

!!! warning "Using functions"
    If you utilize in your code some of the functions provided in the different packages for extracting the fields, you must be careful not to replace these.
    It is hence advised to use replace all only in the *data* folder.
