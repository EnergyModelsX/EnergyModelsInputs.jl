# Release notes

## Unversioned

### Breaking changes

* Replaced the case descriptions `CaseDesc`, `FVCaseDesc`, `GeoCaseDesc`, and `FVGeoCaseDesc` by the composable `ElementCaseDesc`, a vector of element descriptions with one description per collection in the case file.
* Methods for `create_case` dispatching on the removed case descriptions must dispatch on `CaseData{ElementCaseDesc}` or be replaced by methods for `create_elements`.
* Moved `ELEMENT_MAP` from the `EnergyModelsRecedingHorizon` extension to the base package, which maps the field `element` of future values to `AbstractElement` supertypes, and removed `ELEMENT_FUN_MAP` and the string `TransmissionMode`.
* The functions `create_future_values` and `create_single_future_value` receive the vector of all element vectors instead of the nodes, and `create_stor_val_cuts` no longer receives the future value data.
* Declared all mappings of type strings as `const`, so that they can still be extended, but no longer be reassigned.
* Replaced the mapping `INVMODEFIELDS_MAP` of the `EnergyModelsInvestments` extension by the function `inv_mode_fields`, so that a new investment mode requires a method instead of an entry.
* The functions `create_modeltype` and `create_resources` receive the loaded data of the files `global_data.yml` and `resources.yml` instead of the directory of the merged files.
* Renamed the internal functions `merge_case!`, `merge_yaml!`, and `re_add_tags!` to `merge_case`, `merge_yaml`, and `re_add_tags`, as they work on texts instead of files, while `cp_input!` reads the files into a dictionary of texts.
* A subtype of `Sink` without its own `create_single_node` method is created as its own type with the fields of a `RefSink` instead of as `RefSink`, still with a warning.
* A CSV file with several values but without the column `op` or `part` and a missing CAPEX, maximum installed capacity, field of the investment mode, or lifetime of investment data result in an `ArgumentError` instead of a warning or a value of 0.
* Removed the internal functions `get_CAPEX`, `get_max_inst`, `get_initial_cap`, and `get_lifetime` of the `EnergyModelsInvestments` extension, as `get_field` reads the fields directly and throws an `ArgumentError` for missing required fields.
* Moved the extensions for `EnergyModelsCO2`, `EnergyModelsHeat`, `EnergyModelsHydrogen`, `EnergyModelsRecedingHorizon`, and `EnergyModelsRenewableProducers` into these packages as extension `EMInpExt`, accessed with `Base.get_extension(<Package>, :EMInpExt)`.
* Removed arrays of arrays as profiles (`StrategicProfile`s of `OperationalProfile`s); they result in an `ArgumentError` and are given as a profile with the keys `type` and `values` or as a CSV file instead.

### Enhancements

* New collections in the case file are supported through a subtype of `AbstractElementDesc` registered in `ELEMENTDESC_MAP` without a new `create_case` method.
* Future values receive the elements given by the field `element`, so that new future value types can use all elements registered in `ELEMENT_MAP`.
* Wrong or unsupported input (unregistered type strings, areas without availability node) results in an `ArgumentError` naming the problem, and input that is ignored (several `Availability` nodes, elements not written to input files) in a warning.
* Storylines are merged in memory, so that no temporary folders are created in the data folder, and `keep_tmp_files=true` only writes the merged files.
* A subtype of `Availability`, `Source`, `NetworkNode`, or `Storage` without its own `create_single_node` method results in a warning, as it is created with the fields of the reference type.
* Added the constructor `CaseData(𝒯, 𝒫, modeltype; data_path, case, storyline)` with an empty case description, so that tests of extensions can create the case data for, *e.g.*, `create_single_node`.
* Added the method `get_stor_params(capacity, node_data, dir_data, 𝒯, storyline)`, which reads the storage parameter type from the field `<capacity>_parameters_type`, so that readers of storage nodes in extensions require a single call per capacity.
* Profiles of all types can be given inline as a dictionary with the keys `type` (*e.g.*, `partition` or `strategic`) and `values`, nested following the levels of the time structure, and are read like a CSV file.

### Bug fixes

* Fixed the creation of areas without `techs`.
* Fixed the resources of the availability node of an area that a transmission corridor names by its id.
* Fixed the creation of areas whose id ends in a multibyte character.
* Fixed the merge keys and the missing initial capacities of investment data in input files written by `create_input_files` with `YAML` 0.4.18 or later, so that the upper bound of the compat of `YAML` is removed.
* Fixed the storage parameter types written by `create_input_files`, which included the module name if the type was not available in `Main`, so that the input files could not be read.
* Fixed the writing of an `OperationalProfile` by `create_input_files`, which was written as a vector up to `profile_threshold` and hence read as a `StrategicProfile`; it is now always written to a CSV file.
* Fixed the reading of an integer capture rate (`emissions_CO2_capture: 1`), which resulted in a `MethodError`.

### Documentation

* Added the how-to page *Add element collections*.
* Split the page of the internal functions into pages for reading, element descriptions, and writing.
* Documented `create_stor_val_cuts` and removed an empty section of the internal methods of the `EnergyModelsRecedingHorizon` extension.
* Removed the field and library pages of the moved extensions, as their fields are documented in the respective packages.
* Added sections on the packages with an extension, the creation and the tests of an extension to the page *Extend to work with other packages*, and a section on the moved extensions to the page *Update your model to the latest versions*.

### Additional updates

* Removed the dependency on `Distances`, as the haversine distance between areas is calculated by a local function.

## Version 0.8.5 (2026-11-30)

### Public release on GitHub

* Released the existing version with all extensions located within `EnergyModelsInputs`.
* The extensions will be removed in the breaking release 0.9.0, together with other changes.

### Additional updates

* Restricted the compat of `YAML` to 0.4.17, as 0.4.18 writes the merge keys of `create_input_files` in quotes, so that the input files no longer use the default values of their anchors.

## Version 0.8.4 (2026-11-03)

### Enhancements

* Replaced the `KeyError` for unregistered type strings with an `ArgumentError` that names the field.
* Replaced the `UndefVarError` and `KeyError` for missing ramping limits of hydrogen nodes with an `ArgumentError`.
* Replaced the `MethodError` for `InitialData` in models other than `RecHorOperationalModel` with a warning, the data is ignored.
* Node ids are matched exactly first (within an area also without the area prefix) before an id containing the string is used, and several candidates result in a warning.
* The matching of resource, node, area, and mode ids no longer replaces other errors with the typo message.
* A subtype of `Sink` without its own `create_single_node` method results in a warning, as it is created as `RefSink`.
* The key of a file in `storyline_config.yml` takes precedence over the key `case`, while a missing key or an unsupported value results in an `ArgumentError`.
* Files in a folder of a storyline that do not exist in the base folder result in a warning, as they are ignored.
* Keys of a storyline missing in the default file result in a single warning naming the full key, and anchors that cannot be re-added after the merge result in an `ArgumentError`.
* Writing input files for a `RecHorOperationalModel` results in an `ArgumentError`, as it is not implemented.
* Silent fallbacks result in a warning: a CSV file with several values but without the column `op` or `part`, a missing CAPEX or maximum installed capacity of investment data, and an unsupported `cost_loss_type`.

### Bug fixes

* Fixed the creation of hydrogen nodes whose load limits are given with different number types.
* Fixed the reading of cut coefficients given as path to a CSV file within the CSV file of the coefficients.
* Fixed the misspelled key `TransmissionMode` for the field `element` of future values.
* Fixed the merge of storylines for comments, values with spaces or colons, a space before the colon of a key, and keys contained in other keys.
* Fixed the files of the *normal* merge of storylines remaining open.
* Fixed the writing of short `StrategicProfile`s of `OperationalProfile`s, which are now written inline as documented.
* Fixed the anchors of written default elements whose id contains special characters or is contained in another id.

### Documentation

* Restructured the field descriptions as tables with the columns field, parameter, and description, in which the description states the kind of the value and whether the field is optional.
* Added a section on shared field groups covering the table format, the common element fields, the storage element fields, and the kinds of field values.
* Moved the field descriptions into the new section *Field reference* with an introduction on the shared field groups and one page each for `EnergyModelsBase`, `EnergyModelsGeography`, `EnergyModelsInvestments`, and `EnergyModelsRecedingHorizon`.

## Version 0.8.3 (2026-07-01)

### Enhancements

* Added support for `PartitionProfile` time profiles.

## Version 0.8.2 (2026-07-01)

### Enhancements

* Added support for writing a `StrategicStochasticProfile` to a CSV file.

## Version 0.8.1 (2026-06-05)

### Documentation

* Updated the descriptions for investments in storage capacities.
* Added description regarding forbidden characters when using *deep* storylines.
* Added note regarding which capacity is used when the field `invest_capacity_initial` is specified.
* Unified the headings of the field info files, including their links.
* Unified the description of the storage parameters to reduce the text.

### Enhancements

* Added the potential for a single point for path definitions for time profiles.
* Allow for `storage_behavior` for `CO2Storage`.

## Version 0.8.0 (2026-04-17)

### Breaking changes

* Adjusted to the changes introduced in [`EnergyModelsInvestments` 0.9](https://github.com/EnergyModelsX/EnergyModelsInvestments.jl/releases/tag/v0.9.0):
  * Breaking change required as early retirement is now allowed.
  * Early retirement changes the model behavior.
* All dependencies increased.

## Version 0.7.5 (2026-04-17)

### Bug fixes

* Fixed a bug when `GenAvailability` or `GeoAvailability` was used for direct link specification without specifying the field `resource`.

### Additional updates

* Added support for profile reading for `StrategicStochasticProfile`.
* Improved the documentation:
  * Added a description for distance utilization for `TransmissionMode`s.
  * Added an improved description on how to utilize the package.
  * Fixed errors in the description of `PumpedHydroStor` and `HydroStor`.
  * Added a more detailed description of potential problems with storylines.

## Version 0.7.4 (2026-03-20)

### Added support for new or changed nodes in `EnergyModelsHeat`

* `ThermalEnergyStorage` nodes have the potential for discharge parameters through the field `discharge_parameters_type`.
* Added support for `BoundRateTES`.

### Added support for [`EnergyModelsRecedingHorizon`](https://github.com/EnergyModelsX/EnergyModelsRecedingHorizon.jl)

* Added support for `FutureValue` types:
  * `TypeFutureValue` allows (theoretically) to have a future value for all types, although the implementation in `EMRH` only supports `Node`s.
  * `StorageValueCuts` introduced to provide an approach for valuation of the storage value in the last operational period with two potential approaches for incorporating the individual `StorageValueCut`s.
* Added support for `RecHorOperationalModel`.
* Added support for `InitData` and `RecedingAccumulating`.
* All methods work as well with `EnergyModelsGeography`.

## Version 0.7.3 (2026-02-02)

### Bugfix

* Fixed a bug for `Battery` with `CycleLife` and `ReserveBattery` with `InfLife`, introduced in commit `c974d3f5aee5a26675aeb1b7aac6a0dacad6a482`.

## Version 0.7.2 (2026-01-08)

### Bugfix

* Fix issue with writing empty `regions.yml` and `transmissions_modes.yml` files.
* Fix bug that forced the string `CO2` on the `co2_instance` when using `EnergyModelsInvestments`.
* Resolved incompatibility between `create_input_files` and reading the resulting files when having nested profiles with varying depth (*e.g.*, `StrategicProfile([FixedProfile(0.0), RepresentativeProfile([FixedProfile(0.2), FixedProfile(2.0)])])`).
  This was resolved by enforcing writing nested profiles to .csv files by setting `max_length(::TimeProfile) = typemax(Int64)` for such profiles.

### Enhancement

* Enable control of the default metadata to be printed on the top lines of the generated `.csv`-files.
* Enable reading nested time profiles with, *e.g.*, a combination of `FixedProfile`s and `OperationalProfile`s inside a `StrategicProfile`.
  The input files can then set `op`, `scp`, or `rp` as 1 without needing to add redundant new rows for other `op` values within the same parent period.
  This simplifies the input .csv-files.
* Limit the resources in the availability nodes to the actual resources required based on the connections:
  * This reduces the number of variables, especially when using `EnergyModelsGeography` with regions with different systems.
  * `Availability` nodes are furthermore only created, if required.
    This is important for systems without `EnergyModelsGeography` in which the full network is specified.

### Miscellaneous

* Used `JuliaFormatter` for the code with selective acceptance:
  * Some parts do not make sense in my opinion.
  * Added `whitespace_in_kwargs = false`.
* Set the desired order of the columns in `csv`-files to be "sp", "rp", "scp", "op", and "val".

## Version 0.7.1 (2025-12-18)

### Bugfix

* Fixed a bug when `keep_tmp_files = true`.

## Version 0.7.0 (2025-12-18)

### Breaking changes

* Renamed mapping for `ExtensionData`:
  * The name for `Data` was changed to `ExtensionData` in EMB v0.9.1.
  * The mapping change from `EXTRADATA_MAP` to `EXTDATA_MAP` represents that better.
* Renamed fields in cases:
  * We unified the first level names in case files.
  * The following names were adjusted for cases with `EnergyModelsGeography`:
    * `Areas` to `areas` and
    * `Transmissions` to `transmissions`.
* Reworked `ScheduleConstraint` implementation:
  * The current system only allows for a single type of `ScheduleConstraint` while it may be beneficial to have both `MinSchedule` and `MaxSchedule` to provide minimum and maximum bounds at the same time.
  * `ScheduleConstraint` are implemented now as `MinSchedule`, `MaxSchedule`, or `EqualSchedule` in the field `additional_data`.
  * The field `schedule_type` is removed as it is no longer required.
  * All schedule fields are renamed to:
    * `schedule_resource` to `schedule_equal_resource`, `schedule_maximum_resource`, or `schedule_minimum_resource`,
    * `schedule_value` to `schedule_equal_value` `schedule_maximum_value`, or `schedule_minimum_value`,
    * `schedule_flag` to `schedule_equal_flag` `schedule_maximum_flag`, or `schedule_minimum_flag`, and
    * `schedule_penalty` to `schedule_equal_penalty` `schedule_maximum_penalty`, or `schedule_minimum_penalty`.
* Renamed resources:
  * After some internal consideration, we decided to rename all fields that correspond to a resource.
  * These fields now start with `resource_` to highlight that they are a resource, instead of ending with it.
  * The following resources were renamed:
    * `stored_resource` to `resource_stored`,
    * `water_resource` to `resource_water`,
    * `electricity_resource` to `resource_electricity`,
    * `co2_proxy_resource` to `resource_co2_proxy`,
    * `heat_resource` to `resource_heat`, and
    * `driving_force_resource` to `resource_driving_force`.
  * The exception to this practice is `schedule_resource`, as in this case, `schedule` is a prefix for determining that we are using scheduling data.
* Changed the path definition for time profiles:
  * Paths are now relative to the specified main folder (argument `datafolder`) input to the functions `setup_case` and `setup_case_model`.
  * Removal of `eval(Meta.parse())` in the path specifications, implying that one can no longer use `joinpath`.
    Instead, you must specify the path.
    Both `/` and `//` are working on Windows and Linux systems.
  * If you created new methods in which you utilize the function `time_profile`, *e.g.*, through the function `create_single_node`, then you must adjust your functions.

### Folder structure for files

* We introduce the potential for splitting the individual YAML files.
* This is achieved through subfolders, but requires care with respect to the naming and structures of the individual subfiles.
* The approach is explained in detail in the documentation.

### Miscellaneous changes

* Allow for defaults used within a file through moving to `OrderedDict` from `Dict`.
* Removed the logging disabling introduced in Version 0.6.0 as it is solved in `YAML.jl`.
* Allow for a different id for the CO₂ resource through the field `co2_instance` in `global_data.yml`.
  If not specified, it falls back to `CO2`.

## Version 0.6.4 (2025-09-05)

### Transmission CAPEX

* Allow for a distance independent parameter for `invest_capacity_CAPEX` and `invest_capacity_CAPEX_offset`.

### Bugfix

* Fixed a bug in the automatic calculation of the distances as the package `Distances.jl` uses (longitude, latitude) compared to the standard approach of (latitude, longitude).

## Version 0.6.3 (2025-09-02)

* Fixed a bug in which the offset is not multiplied by the distance, if `cost_loss_type` specified as `relative`.

## Version 0.6.2 (2025-08-06)

* Added a new function `setup_case` that does not create the `JuMP` model.
  This function can be used when debugging `Case` creation to avoid the overhead of `JuMP` model creation.
* Provide a concise error message if people do not include the correct resource, node, area, transmission mode (not used in the current version).

## Version 0.6.1 (2025-06-11)

### Improvements

* Added functionality for creating input files from a `case` variable. This extension requires EnergyModelsHeat v0.1.2.

### Bugfix

* Enabled reading csv files for the `t_supply` and `t_return` fields of a `ResourceHeat`.

## Version 0.6.0 (2025-05-12)

### Breaking changes

* The arguments of the majority of the internal functions were adjusted.
  As a consequence, when dispatching on these functions, it is necessary to adjust the arguments in the new methods.
* The arguments for the exported function `setup_case_model` were adjusted to account for the changes in `BaseCase` and  `GeoBaseCase`.
* The exported types `BaseCase` and `GeoBaseCase` include now the names of all files with a constructor limiting it to the `case_name`.
* The exported utility functions were adjusted and partially renamed:
  * `resource_match` was renamed to `match_resource`,
  * included exports for `create_data` and `get_stor_params`, and
  * removed the export of `create_resources`

### Bugfix

* Fixed ordering of `_OPEX_fixed` and `_OPEX_variable` for `StorCapOpex`.
  This is now also tested.
* Adjusted the yaml read functions to avoid specifically the *[`@error` message from the YAML package for YAML merge keys](https://github.com/JuliaData/YAML.jl/issues/243)*.

### Additional changes

#### Improvements

* Restructured the internal argument flows, including functions which should be dispatched on.
* Improved the internal structure, including improved docstrings.
* Based the examples on the examples from `EnergyModelsBase`, added examples from `EnergyModelsRenewableProducers` and `EnergyModelsHeat`.
* Restructured the internal library and included the `EnergyModelsInvestments` and `EnergyModelsGeography` extension docstrings into the internal library.

#### Changes to `CaseData` and `CaseDesc`

* Made `CaseData` parametric to reduce the number of repetitions in the `EMG` extension.
* Include the different file names in `BaseCase` and `GeoBaseCase`.
* Rewrote how `CaseData` is created to simplify the approach.

#### Included new packages

* Add extensions for support of `EnergyModelsHydrogen` and `EnergyModelsHeat`:
* This includes
  * incorporation of all required types,
  * tests and test data for the extension, and
  * documentation for the extension.

#### Changed naming of functions

* The following types were renamed:
  * `AbstractCase` to `AbstractInputCase` and
  * `AbstractGeoCase` to `AbstractGeoInputCase`.
* The following core functions were renamed:
  * `create_modeltype_inst` with `create_modeltype`,
  * `create_extradatas` with `create_data` and
  * `create_single_extradata` with `create_single_data`.
* The following utility functions were renamed:
  * `get_charge_parameters`, `get_level_parameters`, and `get_charge_disparameters` replaced by a single version called `get_stor_params`,
  * `resource_match` with `match_resource`,
  * `to_node` with `match_node`,
  * `to_area` with `match_area`,
  * `to_modes` with `match_mode`,
  * `global_data` with `get_modeltype`,
  * `time_structure` with `get_time_struct` (consistency with EMB 0.9),
  * `products` with `get_products` (consistency with EMB 0.9),
  * `techs` with `get_nodes` (consistency with EMB 0.9),
  * `links` with `get_links` (consistency with EMB 0.9),
  * `areas` with `get_areas` (consistency with EMG 0.11), and
  * `transmissions` with `get_transmissions` (consistency with EMG 0.11).
* The following merge functions were renamed to highlight that they modify the case:
  * `re_add_tags` with `re_add_tags!`,
  * `merge_case` with `merge_case!`,
  * `merge_inputs_storyline` with `merge_inputs_storyline!`,
  * `merge_yaml` with `merge_yaml!`, and
  * `merge_yaml_deep` with `merge_yaml_deep!`.
* The following functions were removed:
  * `create_globaldata` as the entry was removed.

#### Added support for the latest versions of the included package

* `EnergyModelsBase`:
  * 0.8.1 -> 0.9
  * Required changes to function `create_case` for the new `Case` type.
* `EnergyModelsRenewableProducers`:
  * 0.6.2 -> 0.6.5
  * No changes required, except for increase in the version number.
  * Added support for `HydroReservoir`, `HydroGate`, `HydroGenerator`, `HydroPump`, `Battery`, and `ReserveBattery`.
* `EnergyModelsGeography`:
  * 0.10 -> 0.11
  * Inclusion of checks required adjustment of the input data set for the tests.
  * Required changes to function `create_case` for the new `Case` type.
* `EnergyModelsCO2`:
  * 0.7.5 -> 0.7.6
  * No changes required, except for increase in the version number.

## Version 0.5.1 (2024-12-04)

* Add extension for support of `EnergyModelsCO2`:
  * Tests and test data for the extension.
  * Documentation for the extension.
  * Restructured the documentation for the extension.
* Add extension for support of `EnergyModelsRenewableProducers`:
  * Tests and test data for the extension.
  * Documentation for the extension.
* Remove duplicated `time_profile` from exports.

## Version 0.5.0 (2024-10-29)

* Update Julia requirement to 1.10
* Updated to latest versions of dependency:
  * `TimeStruct`: 0.8.0 -> 0.9.0
  * `EnergyModelsBase`: 0.8.0 -> 0.8.1
  * `EnergyModelsInvestments`: 0.7.1 -> 0.8.1
* Change to initial capacity and behaviour for fixed and binary investments as introduced in new version of `EnergyModelsInvestments` and corresponding changes to tests.
* Add `RESOURCE_MAP` for possibility to dispatch on new resource types

## Version 0.4.0 (2024-10-23)

* Update name of package to `EnergyModelsInputs`.
* Update certain field names.
* Update documentation with:
  * comments in yaml snippets.
  * links to structures in external documentation.
  * add name of parameter of the structures in documentation.

## Version 0.3.0 (2024-10-01)

* Updated to latest versions of dependency:
  * `TimeStruct`: 0.7.0 -> 0.8.0
  * `EnergyModelsBase`: 0.6.6 -> 0.8.0
  * `EnergyModelsGeography`: 0.8.0 -> 0.10.0
  * `EnergyModelsInvestments`: 0.5.1 -> 0.7.1
* Added initial documentation and improvements to docstrings such as correction of typos.
* Update of functions that are exported by the package.
* Change name of main package function to `setup_case_model`.

## Version 0.2.0 (2024-05-15)

* Extended tests.
* Updated for compatibility with updated dependencies.
* consistency changes: e.g. renaming of functions.

## Version 0.1.0 (2022-05-06)

* Initial version.
