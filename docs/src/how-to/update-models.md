# [Update your model to the latest versions](@id how_to-update)

`EnergyModelsInputs` is still in a pre-release version.
Hence, there are frequently breaking changes occurring, although we plan to keep backwards compatibility.
This document is designed to provide users with information regarding how they have to adjust their models to keep compatibility to the latest changes.

## [Adjustments from 0.6.x](@id how_to-update-06)

### [Extension data mapping](@id how_to-update-06-ext_data)

We renamed the mapping for extension data from `EXTRADATA_MAP` to `EXTDATA_MAP` to reflect the renaming of `Data` to `ExtensionData` in `EnergyModelsBase` 0.9.1.
If you registered your own data types, you must register them in `EXTDATA_MAP` instead.

### [Scheduling constraints types](@id how_to-update-06-sched_con)

We reworked the [`ScheduleConstraint`](@extref EnergyModelsRenewableProducers.ScheduleConstraint) introduced through `EnergyModelsRenewableProducers` as it was not able to include two different types of [`ScheduleConstraint`](@extref EnergyModelsRenewableProducers.ScheduleConstraint).

To this end, we changed the naming of the following fields depending on the chosen `schedule_type`.
Furthermore, the field `schedule_type` is no longer required.
Instead, you have to use the value you used for `schedule_type` within the array of `additional_data`.

1. `schedule_type = EqualSchedule`:
   * The name in `additional_data` was changed from `ScheduleConstraints` to `EqualSchedule`
   * Name changes for the specifications:

     | Old name | New name |
     | :------- | :------- |
     | `schedule_resource` | `schedule_equal_resource` |
     | `schedule_value` | `schedule_equal_value` |
     | `schedule_flag` | `schedule_equal_flag` |
     | `schedule_penalty` | `schedule_equal_penalty` |

2. `schedule_type = MaxSchedule`:
   * The name in `additional_data` was changed from `ScheduleConstraints` to `MaxSchedule`
   * Name changes for the specifications:

     | Old name | New name |
     | :------- | :------- |
     | `schedule_resource` | `schedule_maximum_resource` |
     | `schedule_value` | `schedule_maximum_value` |
     | `schedule_flag` | `schedule_maximum_flag` |
     | `schedule_penalty` | `schedule_maximum_penalty` |

3. `schedule_type = MinSchedule`:
   * The name in `additional_data` was changed from `ScheduleConstraints` to `MinSchedule`
   * Name changes for the specifications:

     | Old name | New name |
     | :------- | :------- |
     | `schedule_resource` | `schedule_minimum_resource` |
     | `schedule_value` | `schedule_minimum_value` |
     | `schedule_flag` | `schedule_minimum_flag` |
     | `schedule_penalty` | `schedule_minimum_penalty` |

### [Case field names](@id how_to-update-06-case_field)

We changed the naming for the fields in the main file when using `EnergyModelsGeography`:

| Old name | New name |
| :------- | :------- |
| `Areas` | `areas` |
| `Transmissions` | `transmissions` |

### [Time profile approach](@id how_to-update-06-time)

We allow for the incorporation of time profiles using CSV files as outlined in the section *[CSV files](@ref man-format-csv)*.
Previously, we utilized an approach in which the string was evaluated within the model and was relative to the path from which the case was created.
This was problematic as it did not allow for running functions from other directories without updating the paths.

In 0.7, we introduce a new approach in which the path is *relative* to the main folder specified in the argument `datafolder` of the functions [`setup_case`](@ref) and [`setup_case_model`](@ref).
We furthermore removed the potential for using functions within the string as we do no longer evaluate the provided string.

!!! warning "Required changes"
    1. You must update all strings representing CSV files in your model to be relative to the `datafolder`.
       It is furthermore important that it is a pure string that does not require evaluation in the package.
       You can use in this case `/` and `//`  as separators between the individual folders.
    2. If you created methods in which you call the function [`time_profile`](@ref) or [`resource_dict`](@ref) (when using the method including the time structure), you must adjust the input arguments.
       This is normally the case if you created new methods for the functions [`create_single_node`](@ref EnergyModelsInputs.create_single_node), [`create_single_resource`](@ref EnergyModelsInputs.create_single_resource), [`create_single_area`](@ref EMGExt.create_single_area), or [`create_single_transmission_mode`](@ref EMGExt.create_single_transmission_mode).

### [Resource naming](@id how_to-update-06-case)

Starting from version 0.7.0, we introduced a unified approach for naming resources in the input sheets.
The new names for all resource fields is starting now with `resource_` to highlight that the input must be one of the specified resources in the `resources.yml` file.
The following resources were renamed

| Old name | New name | Package |
| :------- | :------- | :------ |
| `stored_resource` | `resource_stored` | `EnergyModelsBase` (all storage utilization) |
| `water_resource` | `resource_water` | `EnergyModelsRenewableProducers` |
| `electricity_resource` | `resource_electricity` | `EnergyModelsRenewableProducers` and `EnergyModelsHydrogen` |
| `co2_proxy_resource` | `resource_co2_proxy` | `EnergyModelsCO2` |
| `heat_resource` | `resource_heat` | `EnergyModelsHeat` |
| `driving_force_resource` | `resource_driving_force` | `EnergyModelsHeat` |

In practice, you can replace in your input files all used values through the replace all functionality (`CTRL+SHIFT+H` on Windows, `CMD+SHIFT+H` on Mac).

!!! warning "Using functions"
    If you utilize in your code some of the functions provided in the different packages for extracting the fields, you must be careful not to replace these.
    It is hence advised to use replace all only in the *data* folder.

### [`Storyline` changes](@id how_to-update-06-story)

We introduced some changes to the storyline concepts.
We allow now for a different name for the `Default` folder and renamed RefStoryline to [`Storyline`](@ref).

The potential for a different name for the default folder is introduced through the [`BaseStoryline`](@ref).
If you do not provide an input, that is do not include it to the functions [`setup_case`](@ref) or [`setup_case_model`](@ref), it will utilize the folder name *Default* in which you must provide your case data.
You can however also pass an argument as string to [`BaseStoryline`](@ref) and add it as input to [`setup_case`](@ref) or [`setup_case_model`](@ref).
This string corresponds then to the folder of your default case data.

If you have changed the name for your default folder, you must also provide the name to a [`Storyline`](@ref) as second argument.

!!! note "`RefStoryline` to `Storyline`"
    While the naming changes are not breaking as we provide constructor, we highly encourage you to replace `RefStoryline` with `Storyline` in your model to adjust for the changes.
