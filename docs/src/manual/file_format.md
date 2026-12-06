# [File format](@id man-format)

The package relies on input data using the YAML format and timeseries contained in CSV files.
This section presents the structure those files must have to function with this package.

!!! tip "Large YAML files"
    If your YAML files are rather large, you can also split them into multiple sub files.
    This is applicable for `techs.yml`, `regions.yml`, `transmission_modes.yml`, and your `case.yml` file.
    In this case, you **must** utilize instead a folder called `techs`, `regions`, `transmission_modes` or based on your `case` name.

    The names for the subfiles in the folder
    * can have any name as long as they are YAML files in the corresponding folder for `techs`, `regions`, or `transmission_modes` as all YAML files will be included although you cannot use the default functionality for different files, but
    * **must** follow a given structure for the `case` name folder:
      * You cannot include in a single file both `links` and `techs` when not using `EnergyModelsGeography` or `areas` and `transmissions` when using `EnergyModelsGeography`.
      * All files including `Node`s **must** as first line have `techs:` and the proper indentation for the specific nodes.
        The file **must** furthermore start with the prefix *techs_*.
      * All files including `Link`s **must** as first line have `links:` and the proper indentation for the specific links.
        The file **must** furthermore start with the prefix *links_*.
        The file is however not required.
      * All files including `Area`s **must** as first line have `areas:` and the proper indentation for the specific areas.
        The file **must** furthermore start with the prefix *areas_*.
      * All files including `Transmission`s **must** as first line have `transmissions:` and the proper indentation for the specific transmission corridors.
        The file **must** furthermore start with the prefix *transmissions_*.
      * You **must** include a file `settings.yml` if you want to use the approach for specifying the time profile path explicitly through the field `path_time_profiles` field (as *[explained below](@ref man-format-csv)*).
        In this case, you specify the field `path_time_profiles` in the file `settings.yml` and not in any other file in the `case` name folder.
        If you do not want to specify the path to the time profiles, you do not have to add the file `settings.yml`.

    !!! warning
        If you utilize storylines, you **must** have the same structure in the *storyline* folder as in the *Default* folder.
        It is **not** possible to utilize, *e.g.*, a file in the *Default* folder and a folder in the *storyline* folder.

## [YAML files](@id man-format-yaml)

The types of YAML files may vary depending on the packages that you want to use in your model.
The different YAML files and when to include them are presented in the following sections.
The indentation of the file is important and each sublevel must be indented with two spaces: "  ".
For more examples of the file format, please refer to the example input files.
Information regarding the meaning of the fields of each type, can also be found in the documentation of the corresponding package.

All available values are described in the *[field reference](@ref fields-intro)*.

### [`resources.yml`](@id man-format-yaml-resources)

The resource file contains the resources that are included in the model.
They are referenced in the inputs and output of the technologies.

Example:

```yaml
Power: # User-defined name for the resources in the model. The name will be used for
# referencing the resource in all subsequent input fields
  type : ResourceCarrier # Type of resource as defined in EnergyModelsBase
  # (e.g., `ResourceCarrier` and `ResourceEmit`)
  co2_intensity : 0.0 # Emission intensity associated with the resource
CO2:
  type : ResourceEmit
  co2_intensity : 1.0
```

!!! tip "Meaning of the fields"
    If you are uncertain which type you should use, we refer to the *[description in `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-res-types)*.

    Note that the field `co2_intensity` corresponds to the fundamental emissions of an energy carrier when consumed.
    This value is unchanging and based on the carbon content and the heat of combustion of a given energy carrier.

### [`global_data.yml`](@id man-format-yaml-global)

The global data file is used to define global parameters for the study such as the discount rate (`discount_rate`) when using `EnergyModelsInvestments` or the emission limits (`emission_limit`) and emission price (`emission_price`).
It furthermore allows the user to utilize a different name for the CO₂ resource (`co2_instance`).
If the latter is not specified, it will assume that the name for your CO₂ resource is `CO2`.

Example:

```yaml
emission_limit: # Emission limit for all `ResourceEmit` instances
  CO2 : [450, 400, 350, 300] # Here defined for all investment periods
  NG : 1e6 # Here as a fixed value in each investment periods
emission_price: # Cost associated with each unit of emissions for all ResourceEmit instances
  CO2 : [30 ,60, 100, 150]
  NG : 0
discount_rate: 0.07
co2_instance: CO2
```

!!! warning "Specifying limits"
    You **must** specify the fields `emission_limit` and `emission_price` for all instances of [`ResourceEmit`](@extref EnergyModelsBase.ResourceEmit) types.
    The individual types are specified in the [`resources.yml`](@ref man-format-yaml-resources) file.

### [`techs.yml`](@id man-format-yaml-techs)

The technology file is used to define default technologies and links that can be used in the case files.
The first level corresponds to the name of the technology or link and the sublevels include all relevant data.

Example:

```yaml
default_source_ng: &default_source_ng # Name of the node.
# The &-tag defines a default and can be used elsewhere to inherit the data
  type: RefSource # Type of node, by default from `EnergyModelsBase` but can be extended
  capacity: 1e12 # Rated capacity of the node
  OPEX_variable: 30 # Variable operating expenses, i.e., cost per unit of production
  # excluding the costs associated to the input resources
  OPEX_fixed: 0 # Fixed operating expenses, independant of operation, i.e., cost per
  # unit of time in investment periods as a function of the capacity
  output: # Resources produced by the node
    NG: 1 # Name of one or several outputs, must match resource names in `resources.yml`
  additional_data: [InvestmentData] # Array of the additional data in the node, e.g.,
  # investment data or emission data
  invest_capacity_CAPEX: 600 # Capacity expenditures, i.e., cost per unit of capacity
  # installed
  invest_capacity_max_installed: 1e12 # Maximum installed capacity
  invest_capacity_max_add: 200 # Maximum capacity addition in each investment period
  invest_capacity_min_add: 10 # Minimum capacity addition in each investment period
  invest_capacity_investment_mode: Discrete # Type of investment mode, defines rules to
  # apply for capacity additions
  invest_capacity_initial: 20 # Initial capacity
  invest_capacity_increment: 5 # Capacity increments for the Discrete investment type
  invest_capacity_lifetime_mode: Rolling # Defines how the lifetime and its end of life
  # of the node is handled
  invest_capacity_lifetime: 15 # Lifetime of the node in units of investment time
  # (e.g., year)

default_direct: &default_direct # Name of the link and name of the default data reference.
# Link definitions are optional. All links will by default go through the `AvailabilityNode`.
# If a link is defined for a node, all of the links of that nodes must be manually specified.
  type: Direct # Type of link, only `Direct` is supported by default
  formulation: Linear # Formulation of link, only `Linear` is supported by default
  to: # Origin node, left empty here as it defines default data and should be defined
  # for each link
  from: # Destination node, left empty here as it defines default data and should be
  # defined for each link
```

### [`regions.yml`](@id man-format-yaml-regions)

Similarly to the technology file, the region file is used to define default regions that can be applied to different areas with similar energy system to reduce the file sizes and limit repetitions.
The aim of a default region is to allow for a simple representation of a given set of technologies and links within a region.

The default regions can themselves use default technologies.

Example:

```yaml
default_region: &default_region # Name of default region and tag for default data
  source_ng: # Name of the node
    <<: *default_source_ng # Reference to a default data tag for a node, reusing all
    # default data

  sink: # Name of the node
    <<: *default_sink # Reference to a default data tag for a node, overwriting some data
    capacity: 10 # overwriting the default node capacity
    penalty_surplus: 20 # overwriting the default penalty surplus (cost per unit of
    # excess resource)
    penalty_deficit: 1e6 # overwriting the default penalty deficit (cost per unit of
    # missing resource)
```

!!! warning "Technology names"
    All technology names within a region must be unique and not be subsets of other names.
    While the former is implicitly enforced by the YAML standard, the latter is required for the identification of nodes based on their name.
    It is, *e.g.*, not possible to name one technology `hydro` and another `pumped_hydro` as `hydro` occurs within `pumped_hydro`, and hence, make it impossible to identify the `hydro` node.

### [`transmission_modes.yml`](@id man-format-yaml-tm)

This file is used to define the default transmission modes.
The first level contains the names of the transmission modes to be defined.
The sublevels include the type, its name, and other corresponding fields.

Example:

```yaml
overheadline_50MW: &default_overhead # Id of transmission mode and default data tag
  type: RefStatic # Type of transmission mode as defined by EnergyModelsGeography
  name: Powerline_50 # Name of transmission mode
  resource: Power # Name of resource transported
  capacity: 50 # Capacity of transmission mode
  loss: 0.05 # Loss in transmission mode as absolute value or per km based on nodes
  # coordinates
  OPEX_variable: 0 # Variable operating expenses, i.e. cost per unit of transmission
  OPEX_fixed: 0 # Fixed operating expenses, independant of operation, i.e. cost per
  # unit of time in investment periods
  directions: 2 # allowed flow directions, 1 is unidirectional, 2 is bidirectional
  cost_loss_type: relative # Defines whether the given loss is absolute or relative to
  # distance
  additional_data: [InvestmentData] # Array of the additional data in the node, e.g.
  # investment data or emission data
  invest_capacity_CAPEX: 500 # Capacity expenditures, i.e. cost per unit of capacity installed
  invest_capacity_max_installed: 1000 # Maximum installed capacity, Maximum number of
  # units of capacity that the node can have
  invest_capacity_max_add: 1000 # Maximum capacity addition in each investment period
  invest_capacity_min_add: 0 # Minimum capacity addition in each investment period
  invest_capacity_investment_mode: null # Type of investment mode, here the default
  # Continuous will be used
  invest_capacity_initial: null # Initial capacity, irrevelevant for this investment mode
  invest_capacity_increment: null # Capacity increments, irrelevant for this investment mode
  invest_capacity_CAPEX_offset: 0 # Cost offset for the CAPEX for investment mode
  # SemiContinuousOffset, irrelevant for this investment mode
```

### [Case file](@id man-format-yaml-case)

The case file *case_name*.yml where *case_name* is the name of the case you are defining.

#### [Standard case file](@id man-format-yaml-case-standard)

In the case without the package `EnergyModelsGeography`, the first level contains `techs` and `links`.
The sublevel of `techs` contains the name of the node, and for each of them their type and then the different fields required for the node type.
This works similarly for the `links`.
Reference to default technologies contained in the file [`techs.yml`](@ref man-format-yaml-techs) can be made.

Here is an example of a simple case file with two nodes:

```yaml
techs: # Section of case file for technologies/nodes in the case, this name must be used
  source_ng: # Name of the node
    type: RefSource
    <<: *default_source_ng # Applying the default data for node with tag default_source

  sink: # Definition of node without use of default data
    type: RefSink
    capacity: 35
    penalty_surplus: 0
    penalty_deficit: 1e6
    input:
      NG: 1
    additional_data:

links: # Section of case file for manually defined links in the case, this name must be used
  source_ng-sink: # Definition of a direct link between the two nodes
    type: Direct
    formulation: Linear
    from: source_ng
    to: sink
```

!!! warning "Specifying links"
    `Node`s coupled by specified `Link`s will not be connected automatically to an `Availability` node.
    This implies that you must also specify the `Availability` node in this case to avoid isolated networks.

    In above's example, we would not create the availability node as there are no nodes that do not have a specified `Link`.

As it is the case for *[`regions.yml`](@ref man-format-yaml-regions)*, it is necessary to have unique names for each technology.
This includes that a name of one technology is not allowed to occur in the name of another technology.

!!! tip "Inclusion of default descriptions"
    We use the `<<: * tag` to define a reference to a default technology.
    In this case, we have defined a technology called `default_source_ng` as described in a file [techs.yml](@ref man-format-yaml-techs).

#### [Case file with `EnergyModelsGeography`](@id man-format-yaml-case-geo)

When using `EnergyModelsGeography`, the structure of the case file is different.
The first level is now `areas` and `transmissions`.
`areas` is used to define the location of each area, with their name (`name` and `id`), and then, their coordinates (`longitude` and `latitude`), the type of area (`type`) and other parameters for this type of area (not shown in the example).
The fields `techs` and `links`, as for the *[case without `EnergyModelsGeography`](@ref man-format-yaml-case-standard)*, define the energy system inside each area.
This implies that the areas can include differing topologies.

The transmissions are defined by their name (as second level), and then the areas they connect to (to be specified by the field `name` of the area) and their transmission modes (modes).

References to default technologies, default areas, and default transmission modes, respectively contained in [`techs.yml`](@ref man-format-yaml-techs), [`regions.yml`](@ref man-format-yaml-regions) and [`transmission_modes.yml`](@ref man-format-yaml-tm), can be made.

Example:

```yaml
areas: # Section of case file for areas, this name must be used
  Berg: # Internal name for area, used for id and name field if not specified
    name: Bergen # Name of the area
    id: BGO # ID of the area
    latitude: 60.389
    longitude: 5.334
    type: RefArea # Type of the area as defined in `EnergyModelsGeography`, e.g., `RefArea` and
    # LimitedExchangeArea
    techs:
      <<: *default_region
  Trondheim: # Internal name for area, here it will be used for the name and the id.
    latitude: 63.437
    longitude: 10.398
    type: RefArea
    techs: # technology section, this section name must be used, the structure is the same
    # as for case files without `EnergyModelsGeography`
      <<: *default_region # Use nodes defined in default_region

transmissions: # transmissions section, this name must be used
  Ber-Tro: # Name of the transmission
    from: Bergen # Origin area, the value has to correspond to the `name` field
    to: Trondheim # Destination area
    modes: # Transmission modes section, this name must be used
      powerline: # Name of the transmission mode, here inheriting values from `default_overhead`
        <<: *default_overhead
      LNG_ship: # Name of the transmission mode, here inheriting values from `default_lng_ship`
        <<: *default_lng_ship
```

### [`storyline_config.yml`](@id man-format-yaml-config)

The `storyline_config.yml` file is different from the other input files as it does not contain any input data for the model.
It is instead only used to define which method to use with storylines (see *[Storylines](@ref man-phil-storylines)*).
It contains a single level, corresponding to the name of the input files, and the data level is the method used with storyline data between normal and deep.

Example:

```yaml
global_data: normal # Shallow replacement of data, sublevels originally included must be
# repeated to be kept
resources: normal
techs: normal
transmission_modes: normal
regions: deep # Deep replacement of data, only data at the given location is replaced.
case: deep
```

## [Profile dictionaries](@id man-format-dict)

A profile can be given inline as a dictionary with the keys `type` and `values`.
The `type` is one of `operational`, `partition`, `strategic`, `representative`, `scenario`, and `strategic_stochastic`.
The `values` of the types `operational` and `partition` are an array of numbers.
The `values` of the types `strategic`, `representative`, and `scenario` are an array whose entries are numbers or nested dictionaries.
The `values` of the type `strategic_stochastic` are an array with an array for each strategic period, which holds the entries of its branches.

```yaml
techs:
  demand_el:
    capacity:                         # OperationalProfile
      type: operational
      values: [5, 6, 7, 6]
  source_el:
    capacity:                         # StrategicProfile of RepresentativeProfiles
      type: strategic
      values:
        - {type: representative, values: [10, 12]}
        - 8                           # FixedProfile in the second strategic period
        - type: representative
          values:
            - {type: operational, values: [5, 6, 7]}
            - 9                       # FixedProfile in the second representative period
```

A number within `values` results in a `FixedProfile` for the respective period.
Nested dictionaries must follow the levels of the time structure: `strategic` or `strategic_stochastic`, `representative`, `scenario`, and `operational` or `partition`.
Levels can be skipped, *e.g.*, an `operational` profile within a `strategic` profile.
A profile cannot contain both the types `operational` and `partition`.

## [CSV files](@id man-format-csv)

The package can handle references to CSV files.
At the lowest level, data can be given as single values, arrays, dictionaries, or strings.
In the case of strings, it will assume it is a path and looks for a csv file at the given location.

!!! note "Relative path"
    The chosen path is *relative* to the main folder specified in the argument `datafolder` of the functions [`setup_case`](@ref) and [`setup_case_model`](@ref).
    You can use in this case `/` and `//`  as separators between the individual folders.
    `\` and `\\` are only working on Windows.

    You can specify the field `path_time_profiles` in your `case` file on the top level, *i.e.*, without indent or in the file `settings.yml` as described above.
    In this case, the path is *relative* to the main folder specified in the argument `datafolder` and **all** time profiles are relative to the joined path.

    As an example, consider the following folder structure (without the files):

    ```text
    datafolder/
    ├─ Default/
    │  └─ time_series/        # Folder including all time series
    └─ Storyline1/
       └─ time_series/        # Folder including all time series for the storyline
    ```

    In this case, you can specify in the `case.yml` file in `Default/`

    ```yaml
    path_time_profiles: Default//time_series
    techs:
      demand_el:
        capacity: demand_el_cap.csv
    ```

    instead of

    ```yaml
    techs:
      demand_el:
        capacity: Default//time_series//demand_el_cap.csv
    ```

    and in the `case.yml` file in `Storyline1/`

    ```yaml
    path_time_profiles: Storyline1//time_series
    ```

    !!! warning
        This approach allows a fast switch between entire sets of time series.
        However, if you only want to change a single time profile in a storyline, you must consider the relative path and potentially add `..//..//Storyline1//time_series//demand_el_cap.csv` in above's case when you only want to change a single profile.

The file starts with metadata rows starting with #.
The metadata covers the name of the serie, the reference to the source, potential processing, and a unit.
The unit will however **not** be used in any calculations.

The following rows are a header row followed by the data.
The data can be in different format depending on the timestructure chosen.
The header and data must at least contain a column `val` but can also contain:

- **`sp`**: The `TimeProfile` has variations in strategic periods.
- **`branch`**: The `TimeProfile` has variations in the branches of a strategic period.
- **`rp`**: The `TimeProfile` has variations in representative periods.
- **`scp`**: The `TimeProfile` has variations in operational scenarios.
- **`part`**: The `TimeProfile` has variations in partitions of operational periods.
  This **cannot** be combined with `op` as it would be contradictory to the concept.
  Furthermore, partitions can only occur in dedicated nodes.
- **`op`**: The `TimeProfile` has variations in operational periods.

See the documentation of the [`time_profile`](@ref EnergyModelsInputs.time_profile) function and of [`TimeStruct`](https://sintefore.github.io/TimeStruct.jl/) for an improved understanding of the respective types.

!!! warning "`TwoLevelTree` support"
    EnergyModelsInputs supports the generation of `StrategicStochasticProfile`s.
    This is however only the case when you provide as input a `TwoLevelTree` time structure.
    It is not possible to provide the header `branch` for a `TwoLevel` time structure.
    In this case, all subsequent branches will be attached to the first branch resulting in an assert error in the checks of `EnergyModelsBase`.

An example of a csv file can be found in the tests and a template in the examples.

## [Folder Structure](@id man-format-folder_struct)

The folder structure is also important.
A folder must be created to hold the files.
The name and location of this folder is up to the user.
Inside this folder, a folder named *Default* must be created.
This folder **must** include all files mentioned above.
In addition to the default folder, additional folders can be used to define the storylines.
In this case, the folder name should be the name of the storyline.
