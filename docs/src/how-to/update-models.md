# [Update your model to the latest versions](@id how_to-update)

`EnergyModelsInputs` is still in a pre-release version.
Hence, there are frequently breaking changes occurring, although we plan to keep backwards compatibility.
This document is designed to provide users with information regarding how they have to adjust their models to keep compatibility to the latest changes.

## [Adjustments from 0.8.x](@id how_to-update-08)

### [Moved extensions](@id how_to-update-08-ext)

The extensions for `EnergyModelsCO2`, `EnergyModelsHeat`, `EnergyModelsHydrogen`, `EnergyModelsRecedingHorizon`, and `EnergyModelsRenewableProducers` moved from `EnergyModelsInputs` into these packages.
Each package includes the extension `EMInpExt`, which is loaded if both the package and `EnergyModelsInputs` are loaded.
The fields of the types are described in the documentation of the packages, see *[Packages with an extension](@ref ext-gen-pkgs)*.

Your input files do not require any changes.

!!! warning "Required changes"
    1. You must use a version of the package that includes the extension `EMInpExt`.
       Otherwise, the types of the package are not registered, and reading the input files results in an error.
    2. If you accessed an extension directly, you must access it through the package, *e.g.*, `Base.get_extension(EnergyModelsRenewableProducers, :EMInpExt)` instead of `Base.get_extension(EnergyModelsInputs, :EMRPExt)`.

### [Case descriptions](@id how_to-update-08-case_desc)

We replaced the case descriptions `CaseDesc`, `FVCaseDesc`, `GeoCaseDesc`, and `FVGeoCaseDesc` by the composable [`ElementCaseDesc`](@ref EnergyModelsInputs.ElementCaseDesc).
It includes one element description for each collection in the case file, *e.g.*, a [`NodeLinkDesc`](@ref EnergyModelsInputs.NodeLinkDesc) for `techs` and `links`.

Your input files do not require any changes.

!!! warning "Required changes"
    If you created methods for the function [`create_case`](@ref EnergyModelsInputs.create_case) dispatching on `CaseData` with one of the removed case descriptions, you must dispatch on `CaseData{ElementCaseDesc}` instead.
    If your method adds new elements, you should instead create a new element description as described in *[Add element collections](@ref how_to-add_elem_coll)*.

### [Future values](@id how_to-update-08-fv)

We reworked the selection of the elements of future values through the field `element`.
The mapping `ELEMENT_MAP` moved from the `EnergyModelsRecedingHorizon` extension to the base package.
It maps the strings to the `AbstractElement` supertypes `Node`, `Link`, and `Area` instead of the mappings of their types.
The mapping `ELEMENT_FUN_MAP` and the string `TransmissionMode` were removed.

Your input files do not require any changes.

!!! warning "Required changes"
    1. If you created methods for the function `create_single_future_value`, you must replace the argument `𝒩::Vector{<:EMB.Node}` by the vector of all element vectors `𝒳ᵛᵉᶜ::Vector{Vector}`.
       The function is located in the extension `EMInpExt` of `EnergyModelsRecedingHorizon`, see its *[documentation](https://energymodelsx.github.io/EnergyModelsRecedingHorizon.jl/stable/how-to/use_input_files/)*.
    2. If you called the function `create_stor_val_cuts`, you must remove the argument `fv_data`.
    3. If you registered elements in `ELEMENT_MAP` or `ELEMENT_FUN_MAP`, you must register their supertype in `ELEMENT_MAP` and add methods to the functions [`element_accessor`](@ref EnergyModelsInputs.element_accessor) and [`element_type_map`](@ref EnergyModelsInputs.element_type_map), as described in *[Reference the new elements](@ref how_to-add_elem_coll-ref)*.

### [Model types and resources](@id how_to-update-08-model)

The functions [`create_modeltype`](@ref EnergyModelsInputs.create_modeltype) and [`create_resources`](@ref EnergyModelsInputs.create_resources) receive the loaded data of the files `global_data.yml` and `resources.yml` instead of the directory of the merged files.

Your input files do not require any changes.

!!! warning "Required changes"
    If you created methods for the function [`create_modeltype`](@ref EnergyModelsInputs.create_modeltype) for your own model type, you must replace the argument `dir_dest::String` by `data::Dict` and remove the loading of the file `global_data.yml`.

### [Wrong or incomplete input](@id how_to-update-08-input)

We changed the handling of wrong or incomplete input:

* A subtype of `Sink` without its own method for the function [`create_single_node`](@ref EnergyModelsInputs.create_single_node) is created as its own type with the fields of a `RefSink` instead of as `RefSink`, still with a warning.
* A subtype of `Availability`, `Source`, `NetworkNode`, or `Storage` without its own method for the function [`create_single_node`](@ref EnergyModelsInputs.create_single_node) results in a warning, as it is created with the fields of a `GenAvailability`, `RefSource`, `RefNetworkNode`, or `RefStorage`.
* A CSV file with several values for the operational periods, but neither the column `op` nor `part`, results in an error instead of using the first value with a warning.
* A missing CAPEX, maximum installed capacity, field of the investment mode, or lifetime of investment data results in an error instead of a warning or a value of 0.

!!! warning "Required changes"
    If your input files result in one of the new errors, you must add the missing column or field, as described in the *[Field reference](@ref fields-intro)*.
    If you use a subtype of `Sink` with other fields than a `RefSink`, you must add a method for the function [`create_single_node`](@ref EnergyModelsInputs.create_single_node), as described in *[Add a function for your new type](@ref ext-gen-new_pkg-fun)*.
    If you rely on the methods for `Availability`, `Source`, `NetworkNode`, or `Storage` for a type with the fields of the reference type, you can add a method for the function [`_warn_type`](@ref EnergyModelsInputs._warn_type) returning `nothing` to suppress the warning.

### [Profiles](@id how_to-update-08-prof)

Profiles of all types can be given as dictionaries with the keys `type` and `values`, as described in *[Profile dictionaries](@ref man-format-dict)*.
Arrays of arrays of numbers are no longer supported, as their meaning was limited to a `StrategicProfile` of `OperationalProfile`s.

!!! warning "Required changes"
    If you used an array of arrays of numbers as profile, you must replace it by a dictionary or a CSV file, *e.g.*,

    ```yaml
    capacity:
      type: strategic
      values:
        - {type: operational, values: [1, 2]}
        - {type: operational, values: [3, 4]}
    ```

    instead of `capacity: [[1, 2], [3, 4]]`.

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
