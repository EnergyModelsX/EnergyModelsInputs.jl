# [File format](@id man-format)

The package relies on input data using the YAML format and timeseries contained in CSV files.
This section presents the structure those files must have to function with this package.

## [YAML files](@id man-format-yaml)

The types of YAML files may vary depending on the packages that should be used in the modelling.
The different YAML files and when to include them are presented in the following sections.
The indentation of the file is important and each sublevel must be indented with "  ".
Fore more examples of the file format, please refer to the tests' input files.
For more information of the fields related to each type, please refer to the documentation of the corresponding package.

### [`resources.yml`](@id man-format-yaml-resources)

The resource file contains the resources that are needed to run the model and that are referenced in the inputs and output of the technologies.

Example:

```yaml
Power:
  type : ResourceCarrier
  CO2Int : 0.0
CO2:
  type : ResourceEmit
  CO2Int : 1.0
```

!!! tip "Meaning of the fields"
    If you are uncertain which type you should use, we refer to the *[description in `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-res-types)*.

    Note that the field `CO2Int` corresponds to the fundamental emissions of an energy carrier when consumed.
    This value is unchanging and based on the carbon content and the heat of combustion of a given energy carrier.

### [`global_data.yml`](@id man-format-yaml-global)

The global data file is used to define global parameters for the study such as the discount rate (`discount_rate`) when using `EnergyModelsInvestments` or the emission limits (`emission_limit`) and emission price (`emission_price`).

Example:

```yaml
emission_limit:
  CO2 : [450,400,350,300]
  NG : 1e6
emission_price:
  CO2 : [30,60,100,150]
  NG : 0
discount_rate: 0.07
```

!!! note "Specifying limits"
    You **must** specify the fields `emission_limit` and `emission_price` for all instances of [`ResourceEmit`](@extref EnergyModelsBase.ResourceEmit) types.
    The indiviudal types are specified in the [`resources.yml`](@ref man-format-yaml-resources) file.

### [`techs.yml`](@id man-format-yaml-techs)

The technology file is used to define default technologies and links that can be used in the case files.
The first level corresponds to the name of the technology or link and the sublevels include all relevant data.

!!! todo "Exact description"
    We plan to extend the individual fields that can be utilized for each type of `EnergyModelsX` in the near future.
    This will coincide with a revision of the documentation of `EnergyModelsBase`.

Example:

```yaml
NGSource: &default_Source
  type: RefSource
  capacity: 1e12
  OPEX_variable: 30
  OPEX_fixed: 0
  output:
    NG: 1
  data: [InvestmentData]
  invest_CAPEX: 600
  invest_capacity_max_installed: 1e12
  invest_capacity_max_add: 200
  invest_capacity_min_add: 10
  invest_investment_mode: Discrete
  invest_start_capacity: 20
  invest_capacity_increment: 5
  invest_lifetime_mode: Rolling
  invest_lifetime: 15

direct_link: &default_direct
  type: Direct
  formulation: Linear
  to:
  from:
```

### [`regions.yml`](@id man-format-yaml-regions)

Similarly to the technology file, the region file is used to define default regions that can be applied to different areas with similar energy system to reduce the file sizes and limit repetitions.
The aim of a default region is to allow for a simple representation of a given set of technologies and links within a region.

The default regions can themselves use default technologies.

Example:

```yaml
default_region: &default_region
  Source1:
    <<: *default_Source

  Sink1:
    <<: *default_Sink
    capacity: 10
    penalty_surplus: 20
    penalty_deficit: 1e6
```

### [`transmission_modes.yml`](@id man-format-yaml-tm)

This file is used to define the default transmission modes.
The first level contains the names of the transmission modes to be defined.The sublevels include the type, its name, and other corresponding fields.

!!! todo "Exact description"
    We plan to extend the individual fields that can be utilized for each type of `EnergyModelsX` in the near future.
    This will coincide with a revision of the documentation of `EnergyModelsGeography`.

Example:

```yaml
OverheadLine_50MW: &default_overhead
  type: RefStatic
  name: Powerline_50
  resource: Power
  capacity: 50
  loss: 0.05
  OPEX_variable: 0
  OPEX_fixed: 0
  directions: 2
  cost_loss_type: relative
  data: [InvestmentDataTransmission]
  invest_CAPEX: 500
  invest_capacity_max_installed: 1000
  invest_capacity_max_add: 1000
  invest_capacity_min_add: 0
  invest_investment_mode: null
  invest_start_capacity: null
  invest_capacity_increment: null
  invest_CAPEX_offset: 0
```

### [Case file](@id man-format-yaml-case)

The case file *case_name*.yml where *case_name* is the name of the case you are defining.

#### [Standard case file](@id man-format-yaml-case-standard)

In the case without the package `EnergyModelsGeography`, the first level contains `techs` and `links`.
The sublevel of `techs` contains the name of the node, and for each of them their type and then the different fields required for the node type. This works similarly for the `links`.
Reference to default technologies contained in the file [`techs.yml`](@ref man-format-yaml-techs) can be made.

Here is an example of a simple case file with two nodes:

```yaml
techs:
  Source1:
    type: RefSource
    <<: *default_Source

  Sink1:
    type1: RefSink
    capacity: 35
    penalty_surplus: 0
    penalty_deficit: 1e6
    input:
      Resource1: 1
    data:

links:
  Source1-Sink1:
    type: Direct
    formulation: Linear
    from: Source1
    to: Sink1
```

!!! tip "Inclusion of default descriptions"
    We use the `<<: * tag` to define a reference to a default technology.
    In this case, we have defined a technology called `default_Source` as described in a file [techs.yml](@ref man-format-yaml-techs).

#### [Case file with `EnergyModelsGeography`](@id man-format-yaml-case-geo)

When using `EnergyModelsGeography`, the structure of the case file is different.
The first level is now `Areas` and `Transmissions`.
`Areas` is used to define the location of each area, with their name (name and id), and then, their coordinates(lan and lat), the type of area (type) and other parameters for this type of area (not shown in the example)
The fields `techs` and `links`, as for the [case without `EnergyModelsGeography`](@ref man-format-yaml-case-standard), def the energy system inside each area.
This implies that the areas can include differing topologies.

The transmissions are defined by their name (as second level), and then the areas they connect to (to be specified by the field `name` of the area) and their transmission modes (modes).

References to default technologies, default areas, and default transmission modes, respectively contained in [`techs.yml`](@ref man-format-yaml-techs), [`regions.yml`](@ref man-format-yaml-regions) and [`transmission_modes.yml`](@ref man-format-yaml-tm), can be made.

Example:

```yaml
Areas:
  Berg:
    name: Bergen
    id: BGO
    lat: 5.334
    lon: 60.389
    type: RefArea
    techs:
      <<: *default_region
  Trondheim:
    lat: 10.398
    lon: 63.437
    type: RefArea
    techs:
      <<: *default_region

Transmissions:
  Ber-Tro:
    from: Bergen
    to: Trondheim
    modes:
      powerline:
        <<: *default_overhead
      LNG_ship:
        <<: *default_lng_ship
```

### [`config.yml`](@id man-format-yaml-config)

The `config.yml` file is different from the other input files as it does not contain any input data for the model,
It is instead only used to define which method to use with storylines (see *[Storylines](@ref man-phil-storylines)*).
It contains a single level, corresponding to the name of the input files, and the data level is the method used with storyline data between normal and deep.

Example:

```yaml
global_data: normal
resources: normal
techs: normal
transmission_modes: normal
regions: deep
case: deep
```

## [CSV files](@id man-format-csv)

The package can handle references to CSV files. At the lowest level, data can be given as single values, arrays or strings. In the case of strings, it will assume it is a path and look for a csv file at the given location.

The file starts with metadata rows starting with #. The metadata covers the name of the serie, the reference to the source, potential processing, and a unit.
The unit will however **not** be used in any calculations.

The following rows are a header row followed by the data.
The data can be in different format depending on the timestructure chose.
The header and data must at least contain a row `val` but can also contain:

- **`sp`**: The `TimeProfile` has variations in strategic periods.
- **`rp`**: The `TimeProfile` has variations in representative periods.
- **`scp`**: The `TimeProfile` has variations in operational scenarios.
- **`op`**: The `TimeProfile` has variations in operational periods.

See the documentation of the [`time_profile`](@ref CleanExport.time_profile) function and of [`TimeStruct`](https://sintefore.github.io/TimeStruct.jl/).

An example of a csv file can be found in the tests and a template in the examples.

## [Folder Structure](@id man-format-folder_struct)

The folder structure is also important.
A folder must be created to hold the files. The name and location of this folder is up to the user.
Inside this folder, a folder named "Default" must be created
This folder **must** include all files mentioned above.
In addition to the default folder, additional folders can be used to define the stoylines.
In this case, the folder name should be the name of the storyline.

# [Field names](@id man-naming)

In general, the same names as in the original packages are used for fields in the input data corresponding to existing structs. An exception is for the `ExtraData` where we add an identifier in front.
This section provides a reference of the names used:

## [`EMB.EmissionsData`](@id man-naming-emdata)

- **`emissions_type`**: the type of `EMB.EmissionsData` to be used. The string for the different types are defined in the mapping `EMISSIONSDATA_MAP`.
- **`emissions_process`**: emissions per unit produced defined with the id of the CO2 emission resource and the value or array.
- **`emissions_co2_capture`** is the CO₂ capture rate corresponding to the field `co2_capture` in `EMB.EmissionsData`.

## [`EMB.Link`](@id man-naming-link)

- **`type`**: the type of `EMB.Link` to be used. The string for the different types are defined in the mapping `LINK_MAP`.
- **`from`**: id of node from which there is flow into the link.
- **`to`**: id of node to which there is flow out of the link.
- **`formulation`**: is the used formulation of links, which must have the same name as the type of formulation that should be used, for instance `Linear`.

## [`EMB.EnergyModel`](@id man-naming-model)

- **`emission_limit`**: are individual emission limits as value or array for the resources of type `ResourceEmit`.
- **`emission_price`**: are the prices for the different emissions types considered as value or array
- **`r`**: is the discount rate `to be used in the investment optimization.

!!! note
There is no field **`co2_instance`**. The CO2 instance **must** be called `CO2`. 

## [EMB.Resource](@id man-naming-resource)

- **`type`**: the type of `EMB.Resource` to be used given as the name of the struct: e.g. `ResourceEmit`, `ResourceCarrier`.
- **`CO2Int`**: is the the CO₂ intensity as value/array.

## [EMB.Node](@id man-naming-node)

Availability nodes are defined by default by the package and do not require specific inputs.
### [EMB.RefSource](@id man-naming-node-RefSource)

- **`type`**: the type of `EMB.Node` to be used given as the name of the struct. Here: `RefSource`.
- **`capacity`**: is the installed capacity as value or array.
- **`OPEX_variable`**: is the variational operational costs per energy unit produced as value or array.
- **`OPEX_fixed`**: is the fixed operational costs as value or array.
- **`output`**: are the generated `Resource`s and conversion value.
- **`data`**: is the additional data (e.g. for investments) in an array. The elements of the array correspond to the types of `EMB.ExtraData` as defined in `EXTRADATA_MAP`.

### [EMB.RefNetworkNode](@id man-naming-node-RefNetworkNode)

- **`type`**: the type of `EMB.Node` to be used given as the name of the struct. Here: `RefNetworkNode`.
- **`capacity`**: is the installed capacity as value or array.
- **`OPEX_variable`**: is the variational operational costs per energy unit produced as value or array.
- **`OPEX_fixed`**: is the fixed operational costs as value or array.
- **`input`**: are the input `Resource`s and conversion value.
- **`output`**: are the generated `Resource`s and conversion value.
- **`data`**: is the additional data (e.g. for investments) in an array. The elements of the array correspond to the types of `EMB.ExtraData` as defined in `EXTRADATA_MAP`.

### [EMB.RefStorage](@id man-naming-node-RefStorage)

- **`type`**: the type of `EMB.Node` to be used given as the name of the struct. Here: `RefStorage`.
- **`Rate_cap`**: is the installed rate capacity, that is e.g. power or mass flow, as value or array.
- **`Stor_cap`**: is the installed storage capacity, that is e.g. energy or mass, as value or array.
- **`Stor_res`**: is the stored `Resource`'s id.
- **`OPEX_variable`**: is the variational operational costs per energy unit produced as value or array.
- **`OPEX_fixed`**: is the fixed operational costs as value or array.

### [EMB.RefSink](@id man-naming-node-RefSink)

- **`type`**: the type of `EMB.Node` to be used given as the name of the struct. Here: `RefNetworkNode`.
- **`capacity`**: is the installed capacity as value or array.
- **`penalty_surplus`**: are penalties for surplus as value or array.
- **`penalty_deficit`**: are penalties for deficit as value or array.
- **`input`**: are the input `Resource`s and conversion value.
- **`data`**: is the additional data (e.g. for investments) in an array. The elements of the array correspond to the types of `EMB.ExtraData` as defined in `EXTRADATA_MAP`.

## [GEO.Area](@id man-naming-area)

GeoAvailability nodes are added by default by the package and do not need specific inputs.
- **`type`**: the type of `GEO.Area` to be used given as the name of the struct, e.g. `RefArea` or `LimitedExchangeArea`.
- **`id`**: is the name/identifier of the area.
- **`name`**: is the name of the area.
- **`lon`**: is the longitudinal position of the area.
- **`lat`**: is the latitudinal position of the area.
- **`exchange_limit`**: is the amount of resource(s) that can be exchanged with other areas in the case of `LimitedExchangeArea` as one or several pairs of resource id and value/array.

## [GEO.TransmissionMode](@id man-naming-tm)

### [GEO.RefDynamic and GEO.RefStatic](@id man-naming-tm-dynamic_static)

- **`type`**: the type of `GEO.TransmissionMode` to be used given as the name of the struct as defined in `TRANSMODE_MAP`.
- **`name`**: is the name/identifyer of the transmission mode.
- **`resource`**: is the id of the resource that is transported.
- **`capacity`**: is the capacity of the transmission mode as value or array.
- **`loss`**: is the loss of the transported resource during transmission, modelled as a ratio.
- **`OPEX_variable`**: is the variational operational costs per energy unit transported as value or array.
- **`OPEX_fixed`**: is the fixed operational costs per installed capacity as value or array.
- **`directions`**: is the number of directions the resource can be transported, 1 is unidirectional (A->B) or 2 is bidirectional (A<->B).
- **`data`**: is the additional data (e.g. for investments) in an array. The elements of the array correspond to the types of `EMB.ExtraData` as defined in `EXTRADATA_MAP`.

### [GEO.PipeSimple and GEO.PipeLinepackSimple](@id man-tm-naming-pipe)

- **`type`**: the type of `GEO.TransmissionMode` to be used given as the name of the struct as defined in `TRANSMODE_MAP`.
- **`name`**: is the name/identifyer of the transmission mode.
- **`inlet`**: is the `Resource` going into transmission.
- **`outlet`**: is the `Resource` going out of the outlet of the transmission.
- **`consuming`**: is the `Resource` the transmission consumes by operating.
- **`consumption_rate`**: the rate of which the resource `consuming` is consumed, as a ratio of the volume of the resource going into the inlet as a value or array.
- **`capacity`**: is the capacity of the transmission mode as value or array.
- **`loss`**: is the loss of the transported resource during transmission, modelled as a ratio.
- **`OPEX_variable`**: is the variational operational costs per energy unit transported as value or array.
- **`OPEX_fixed`**: is the fixed operational costs per installed capacity as value or array.
- **`directions`**: is the number of directions the resource can be transported, 1 is unidirectional (A->B) or 2 is bidirectional (A<->B).
- **`data`**: is the additional data (e.g. for investments) in an array. The elements of the array correspond to the types of `EMB.ExtraData` as defined in `EXTRADATA_MAP`.
- **`energy_share`**: In the case of `GEO.PipeLinepackSimple` is the storage energy capacity relative to pipeline capacity.

## [GEO.Transmission](@id man-naming-transmission)

- **`from`**: is the area resources are transported from.
- **`to`**: is the area resources are transported to.
- **`modes`**: are the transmission modes that are available.

## [EMI.InvestmentData](@id man-naming-invdata)

### [EMI.InvData](@id man-naming-invdata-invdata)

- **`invest_CAPEX`**: Capital expenditure for the capacity in a strategic period as value or array.
- **`invest_capacity_max_installed`**: Maximum possible installed capacity of the technology in a strategic period as value or array.
- **`invest_capacity_max_add`**: Maximum capacity addition in a strategic period as value or array.
- **`invest_capacity_min_add`**: Minimum capacity addition in a strategic period as value or array.
- **`invest_investment_mode`**: Type of the investment: `BinaryInvestment`, `DiscreteInvestment`, `ContinuousInvestment`, `SemiContinuousInvestment`,  or `FixedInvestment`.
- **`invest_start_capacity`**: Starting capacity in first period as value.
- **`invest_capacity_increment`**: Capacity increment used in the case of `DiscreteInvestment` as value or array.
- **`invest_lifetime_mode`**: Type of handling of the lifetime: `UnlimitedLife`, `StudyLife`, `PeriodLife` or `RollingLife`.
- **`invest_lifetime`**: Duration/lifetime of the technology invested in each period as value or array.

### [EMI.InvDataStorage](@id man-naming-invdata-invdatastorage)

- **`invest_CAPEX_rate`**: Capital expenditure for storage rate, here investment costs of the technology rate in each period as value or array.
- **`invest_rate_max_installed`**: Maximum possible installed rate of the technology in each period.
- **`invest_rate_max_add`**: Maximum rate addition in a strategic period as value or array.
- **`invest_rate_min_add`**: Minimum rate addition in a strategic period as value or array.
- **`invest_CAPEX_stor`**: Capital expenditure, here investment costs of the technology storage volume in each strategic period as value or array.
- **`invest_stor_max_installed`**: Maximum possible installed storage volume of the technology in each strategic period as value or array.
- **`invest_stor_max_add`**: Maximum storage volume addition in one period from the previous as value or array.
- **`invest_stor_min_add`**: Minimum storage volume addition in one period from the previous as value or array.
- **`invest_investment_mode`**: Type of the investment: `BinaryInvestment`, `DiscreteInvestment`, `ContinuousInvestment`, `SemiContinuousInvestment` or `FixedInvestment`.
- **`invest_start_rate`**: Starting rate in first period as value.
- **`invest_start_stor`**: Starting storage volume in first period as value.
- **`invest_rate_increment`**: Rate increment used in the case of `DiscreteInvestment` as value or array.
- **`invest_stor_increment`**: Storage volume increment used in the case of `DiscreteInvestment` as value or array.
- **`invest_lifetime_mode`**: Type of handling of the lifetime: `UnlimitedLife`, `StudyLife`, `PeriodLife`, or `RollingLife`.
- **`invest_lifetime`**: Duration/lifetime of the technology invested in each period as value or array.

### [EMI.TransInvData](@id man-naming-invdata-transinvdata)

- **`invest_CAPEX`**: Capital expenditure for the transmission capacity, here investment costs of the transmission in each period as value or array.
- **`invest_capacity_max_installed`**: Maximum possible installed transmission capacity in each period as value or array.
- **`invest_capacity_max_add`**: Maximum transmission capacity addition in one period from the previous as value or array.
- **`invest_capacity_min_add`**: Minimum transmission capacity addition in one period from the previous as value or array.
- **`invest_investment_mode`**: Type of the investment: `BinaryInvestment`, `DiscreteInvestment`, `ContinuousInvestment`, `SemiContinuousInvestment` or `FixedInvestment`.
- **`invest_start_capacity`**: Starting transmission capacity in first period as value.
- **`invest_capacity_increment`**: Transmission capacity increment used in the case of `DiscreteInvestment` as value or array.
- **`invest_CAPEX_offset`**: offset for the investment cost in the transmission as value or array.