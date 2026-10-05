# [Field names](@id man-field_info)

The name of the fields that must be used for the respective structure parameter is provided in this section.
A short description of each field is also given.
A link to the respective documentation is provided for further details.
In the following list, the name of field is given first, then the name of the corresponding structure parameter in the original packages, as follows: **fieldname**-(*`paramname`*).

## Index

```@contents
Pages = [
    "file_field_info.md",
]
Depth = 2:4
```

## [[`EnergyModelsBase`](https://energymodelsx.github.io/EnergyModelsBase.jl/) input](@id man-field_info-emb)

`EnergyModelsBase` is the core package of `EnergyModelsX`.
It provides a large variety of individual types that represent different technologies within an energy system.

### [[Resources](@extref EnergyModelsBase lib-pub-res-types)](@id man-field_info-emb-resource)

- **`type`**-(*`-`*) is the used type of `Resource` given as the name of the composite type.\
  The currently implemented strings are [`ResourceEmit`](@extref EnergyModelsBase.ResourceEmit) and [`ResourceCarrier`](@extref EnergyModelsBase.ResourceCarrier).
- **`co2_intensity`**-(*`co2_int`*) is the CO₂ intensity as value.

### [[Nodes](@extref EnergyModelsBase lib-pub-nodes)](@id man-field_info-emb-node)

#### [[GenAvailability](@extref EnergyModelsBase.GenAvailability)](@id man-field_info-emb-node-GenAvailability)

`Availability` nodes are defined by default by the package and do not require specific inputs.
It can however be beneficial to specify them explicitly.
This is the case when you want a specified energy system as outlined in *[Case file](@ref man-format-yaml-case)*.
The required input for specifying a `GenAvailability` are:

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `GenAvailability`.
- **`resources`**-(*`input`* and *`output`*) are the ids of the `Resource`s.

The individual fields of a `GenAvailability` node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-availability)*.

#### [[RefSource](@extref EnergyModelsBase.RefSource)](@id man-field_info-emb-node-RefSource)

The individual fields of a `RefSource` node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-source)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `RefSource`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)* and *[additional emission data](@ref man-field_info-emb-emdata)*.\
  The currently implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded).

#### [[RefNetworkNode](@extref EnergyModelsBase.RefNetworkNode)](@id man-field_info-emb-node-RefNetworkNode)

The individual fields of a `RefNetworkNode` node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-network_node)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `RefNetworkNode`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`input`**-(*`input`*) are the ids of input `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)* and *[additional emission data](@ref man-field_info-emb-emdata)*.\
  The currently implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded).

#### [[RefStorage](@extref EnergyModelsBase.RefStorage)](@id man-field_info-emb-node-RefStorage)

The individual fields of a `RefStorage` node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-storage)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `RefStorage`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
- **`charge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the charge capacity of the storage node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the storage node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`input`*) are the ids of the input `Resource`s and corresponding conversion values.
  The conversion value for the stored `Resource` is not considered.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
  The conversion values for all `Resource`s are not considered.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).

!!! note "Fields for storage parameters"
    `RefStorage` nodes require the specification of a capacity for level parameters.
    Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used for `level_parameters_type`.
    Additional parameters **must** be specified depending on the chosen parameter types.
    These parameters are described in detail in the *[section on storage parameter fields](@ref man-field_info-emb-node-RefStorage-stor_par)* below.

##### [[Storage parameter fields](@extref EnergyModelsBase lib-pub-nodes-stor_par)](@id man-field_info-emb-node-RefStorage-stor_par)

The storage parameters can be optional.
The required parameters depend on the chosen *[type of storage parameter](@extref EnergyModelsBase lib-pub-nodes-stor_par)* and the nodal description.

As an example, `RefStorage` have capacities for both `charge` and `level` where `level` **must** include a `capacity`.
As a consequence, you **must** specify in this case the field `level_capacity`

The following fields are introduced for the `charge` capacity.
The required fields are dependent on the `charge_parameters_type`.

- **`charge_capacity`**-(*`capacity`*) is the installed storage charge capacity, that is, *e.g.*, power or mass flow.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  *Required for
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed)*.
- **`charge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense for charging the storage node.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  *Required for
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar)*.
- **`charge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the charge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage charge capacity.\
  *Required for
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed)*.

The following fields are introduced for the `level` capacity.
The required fields are dependent on the `level_parameters_type`.

- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  *Always required*.
- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy or mass unit stored.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  *Required for
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex) and
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar)*.
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the level capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the level capacity.\
  *Required for
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex) and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed)*.

The following fields are introduced for the `discharge` capacity.
The required fields are dependent on the `discharge_parameters_type`.

- **`discharge_capacity`**-(*`capacity`*) is the installed discharge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  *Required for
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed)*.
- **`discharge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy or mass unit received from the storage.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  *Required for
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar)*.
- **`discharge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense related to the discharge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*) for the storage discharge capacity.\
  *Required for
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex) and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed)*.

#### [[RefSink](@extref EnergyModelsBase.RefSink)](@id man-field_info-emb-node-RefSink)

The individual fields of a `RefSink` node are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase nodes-sink)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `RefSink`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`penalty_surplus`**-(*`penalty: :surplus`*) is the penalty for the surplus to the sink, that is a too high delivery of a `Resource`.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`penalty_deficit`**-(*`penalty: :deficit`*) is the penalty for the deficit to the sink, that is a too low delivery of a `Resource`.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`input`**-(*`input`*) are the ids of input `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.\
  The currently implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded).

### [Additional emission data](@id man-field_info-emb-emdata)

The individual fields of the different emission data types are described as well in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-mod_data-data-types)*.

- **`emissions_type`**-(*`-`*) is the used type of `EmissionsData`. The string for the different types are defined in the mapping `EMISSIONSDATA_MAP`.\
  The currently implemented strings are
  [`EmissionsEnergy`](@extref EnergyModelsBase.EmissionsEnergy),
  [`EmissionsProcess`](@extref EnergyModelsBase.EmissionsProcess),
  [`CaptureEnergyEmissions`](@extref EnergyModelsBase.CaptureEnergyEmissions),
  [`CaptureProcessEmissions`](@extref EnergyModelsBase.CaptureProcessEmissions), and
  [`CaptureProcessEnergyEmissions`](@extref EnergyModelsBase.CaptureProcessEnergyEmissions).
- **`emissions_process`**-(*`emissions`*) are the emissions per unit produced defined with the `id` of the emission resource.
  It is only required for
  [`CaptureProcessEmissions`](@extref EnergyModelsBase.CaptureProcessEmissions) and
  [`CaptureProcessEnergyEmissions`](@extref EnergyModelsBase.CaptureProcessEnergyEmissions).
  If you do not provide it for [`EmissionsProcess`](@extref EnergyModelsBase.EmissionsProcess), it will use [`EmissionsEnergy`](@extref EnergyModelsBase.EmissionsEnergy) instead as default.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`emissions_CO2_capture`**-(*`co2_capture`*) is the CO₂ capture rate corresponding to the field `co2_capture` in `EmissionsData`.
  It is only required for
  [`CaptureEnergyEmissions`](@extref EnergyModelsBase.CaptureEnergyEmissions),
  [`CaptureProcessEmissions`](@extref EnergyModelsBase.CaptureProcessEmissions), and
  [`CaptureProcessEnergyEmissions`](@extref EnergyModelsBase.CaptureProcessEnergyEmissions).

### [[`Link`](@extref EnergyModelsBase lib-pub-links-types)](@id man-field_info-emb-link)

- **`type`**-(*`-`*) is the used type of `Link`. The string for the different types are defined in the mapping `LINK_MAP`.\
  The currently implemented string is [`Direct`](@extref EnergyModelsBase.Direct).
- **`from`**-(*`from`*) `id` of the node from which there is flow into the link.
- **`to`**-(*`to`*) `id` of the node to which there is flow out of the link.
- **`formulation`**-(*`formulation`*) is the used formulation of links, which must have the same name as the type of formulation that should be used.\
  The currently implemented string is [`Linear`](@extref EnergyModelsBase.Linear).

### [[`EnergyModel`](@extref EnergyModelsBase lib-pub-mod_data-types)](@id man-field_info-emb-model)

- **`emission_limit`**-(*`emission_limit`*) are individual emission limits for the resources of type `ResourceEmit`.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
  The latter corresponds to changes in the individual strategic periods.
- **`emission_price`**-(*`emission_price`*) are the prices for the different emissions types considered.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
  The latter corresponds to changes in the individual strategic periods.
- **`discount_rate`**-(*`r`*) is the used discount rate in the investment optimization.
  It is only required if you plan to use an `InvestmentModel`.
- **`co2_instance`**-(*`co2_instance`*) is the `id` of the CO₂ resource.

!!! warning "CO₂ as resource"
    The field **`co2_instance`** is optional.
    If it is not specified, the CO₂ resource **must** be called `CO2`.

## [[`EnergyModelsGeography`](https://energymodelsx.github.io/EnergyModelsGeography.jl/) input](@id man-field_info-emg-emg)

`EnergyModelsGeography` extends `EnergyModelsBase` with additional geographical information.
The additional required information is for `Area`s, `Transmission` corridors, and `TransmissionMode`s.

If you want to have a specified network, you must also specify a [`GeoAvailability`](@extref EnergyModelsGeography area_mode-areas-availability) node with the following input:

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `GeoAvailability`.
- **`resources`**-(*`input`* and *`output`*) are the ids of the `Resource`s.

### [[Area](@extref EnergyModelsGeography area_mode-areas-areas)](@id man-field_info-emg-area)

`GeoAvailability` nodes are added by default by the package and do not need specific inputs.
The individual fields of an `Area` are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-areas)*.

- **`type`**-(*`-`*) is the type of `Area` to be used given as the name of the composite type.
  The string for the different types are defined in the mapping `AREA_MAP`.\
  The currently implemented strings are `RefArea` and `LimitedExchangeArea`.
- **`name`**-(*`name`*) is the name of the area.
- **`id`**-(*`id`*) is the identifier of the area.
- **`longitude`**-(*`lon`*) is the longitudinal position of the area.
- **`latitude`**-(*`lat`*) is the latitudinal position of the area.
- **`exchange_limit`**-(*`limit`*) is the amount of resource(s) that can be exchanged with other areas in the case of `LimitedExchangeArea` as one or several pairs of resource `id` and value/array.
- **`techs`**-(*`-`*): are the technologies in the area.
  You have to provide all technologies within an area.
  This is described in the *[File format page](@ref man-format-yaml-case-geo)*.
- **`links`**-(*`-`*): are the links in the area.
  You have to provide all links you want to explicitly specify within an area.
  This is described in the *[File format page](@ref man-format-yaml-case-geo)*.

### [[Transmission](@extref EnergyModelsGeography lib-pub-transmission) corridor](@id man-field_info-emg-transmission)

The individual fields of a `Transmission` corridor are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-trans_corr)*.

- **`from`**-(*`from`*) is the `name` of the `Area` resources are transported from.
- **`to`**-(*`to`*) is the `name` of the `Area` resources are transported to.
- **`modes`**-(*`modes`*): are the transmission modes that are available.
  You have to provide the full transmission mode, either using default or *via* the structures outlined in the next section.
  This is described in the *[File format page](@ref man-format-yaml-case-geo)*.

### [[TransmissionMode](@extref EnergyModelsGeography area_mode-trans_mode)](@id man-field_info-emg-tm)

The individual fields of the `TransmissionMode`s are described in more detail in the *[documentation of `EnergyModelsGeography`](@extref EnergyModelsGeography area_mode-trans_mode)*.

!!! tip "Calculation of parameters"
    `TransmissionMode`s behave slightly different compared to `Node`s or `Area`s.
    Some parameters for `TransmissionMode`s are theoretically both dependent on the installed capacity and the distance between two areas.
    While `EnergyModelsGeography` does not include the distance in the calculation of these parameters, `EnergyModelsInputs` allows the user to specify the chosen calculation option.
    By default, the parameters are absolute to the distance.

    The parameters affected by the distance are in the current implementation the *loss* and the *capital expenses*.

    You can change the behaviour for each `TransmissionMode` through the additional fields:

    - **`cost_loss_type`** specifies whether the cost and loss should be relative or absolute.\
      1. If the value is not specified, it assumes that the specified parameters are absolute and not affected by the distance.
         The same holds if the value is specified as `absolute`.
      2. A value of `relative` implies that the parameter is relative to the distance with a unit `x/km` in which `x` stands for the unit of the parameter of the `TransmissionMode`.
         If you specify the distance (see next field), it utilizes the specified distance.
         This approach allows you to also use other units than `x/km`.
         If you do not specify the distance, it utilizes the calculated distance from the coordinates of the two areas.
         In this case, you **must** specify the parameters `x/km`.
    - **`distance`** specifies the distance for a given `TransmissionMode`.\
      The parameter `distance` is only considered when you utilize `cost_loss_type = "relative"`.
      In this case, the provided value is used for scaling the cost and loss parameters, see above.

#### [[RefDynamic](@extref EnergyModelsGeography.RefDynamic) and [RefStatic](@extref EnergyModelsGeography.RefStatic)](@id man-field_info-emg-tm-dynamic_static)

- **`type`**-(*`-`*) is the type of `TransmissionMode` with the composite type name as defined in `TRANSMODE_MAP`.
  The string for the different types are defined in the mapping `TRANSMODE_MAP`.\
  The currently implemented strings are `RefStatic` and `RefDynamic`.
- **`name`**-(*`id`*) is the name/identifier of the transmission mode.
- **`resource`**-(*`resource`*) is the `id` of the `Resource` that is transported.
- **`capacity`**-(*`trans_cap`*) is the installed capacity of the transmission mode.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`loss`**-(*`trans_loss`*) is the loss of the transported resource during transmission, modelled as a ratio of the input parameter.
  Depending on the chosen value for `cost_loss_type` (see above), it is either relative or absolute.
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit transported.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense per installed transmission capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`directions`**-(*`directions`*) is the number of directions the resource can be transported, 1 is unidirectional (A->B) or 2 is bidirectional (A<->B).
- **`additional_data`**-(*`data`*) is the additional data in an array.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.\
  The currently implemented string for transmission modes is `InvestmentData` (if `EnergyModelsInvestments` is loaded).
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Providing `EmissionsData` is not supported for these types.

#### [[PipeSimple](@extref EnergyModelsGeography.PipeSimple) and [PipeLinepackSimple](@extref EnergyModelsGeography.PipeLinepackSimple)](@id man-tm-field_info-emg-pipe)

- **`type`**-(*`-`*) is the type of `TransmissionMode` with the composite type name as defined in `TRANSMODE_MAP`.
  The string for the different types are defined in the mapping `TRANSMODE_MAP`.\
  The currently implemented strings are
  [`PipeSimple`](@extref EnergyModelsGeography.PipeSimple) and
  [`PipeLinepackSimple`](@extref EnergyModelsGeography.PipeLinepackSimple).
- **`name`**-(*`id`*) is the name/identifier of the transmission mode.
- **`inlet`**-(*`inlet`*) is the `id` of the `Resource` going into transmission.
- **`outlet`**-(*`outlet`*): `id` of the `Resource` going out of the outlet of the transmission.
- **`consuming`**-(*`consuming`*): `id` of the `Resource` the transmission consumes by operating.
- **`consumption_rate`**-(*`consumption_rate`*): the rate of which the resource `consuming` is consumed, as a ratio of the volume of the resource going into the inlet as a value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`capacity`**-(*`trans_cap`*) is the capacity of the transmission mode.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`loss`**-(*`trans_loss`*) is the loss of the transported resource during transmission, modelled as a ratio.
  Depending on the chosen value for `cost_loss_type` (see above), it is either relative or absolute.
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit transported.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense per installed transmission capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`additional_data`**-(*`data`*) is the additional data in an array.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.\
  The currently implemented string for transmission modes is `InvestmentData` (if `EnergyModelsInvestments` is loaded).
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Providing `EmissionsData` is not supported for these types.
- **`energy_share`**-(*`energy_share`*): In the case of [`PipeLinepackSimple`](@extref EnergyModelsGeography.PipeLinepackSimple) is the storage energy capacity relative to the pipeline capacity.

## [[`EnergyModelsInvestments`](https://energymodelsx.github.io/EnergyModelsInvestments.jl/) input](@id man-field_info-emi)

`EnergyModelsInvestments` extends existing models with investment data.
All types are described in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-emi_ext)*.

!!! note "Initial capacity"
    `EnergyModelsInvestments` introduces two different *[`AbstractInvData` subtypes](@extref EnergyModelsInvestments lib-pub-data-conc)*, [`StartInvData`](@extref EnergyModelsInvestments.StartInvData) and [`NoStartInvData`](@extref EnergyModelsInvestments.NoStartInvData).
    The specific type is automatically deduced from the available input fields.
    If you specify the field `invest_capacity_initial` (or the comparable field for storage nodes), it will always create a [`StartInvData`](@extref EnergyModelsInvestments.StartInvData), and hence, use the capacity specified through the field `invest_capacity_initial` as exogenous capacity of an element.

### [[Additional investment data](@extref EnergyModelsBase lib-pub-emi_ext-inv_data)](@id man-field_info-emi-invdata)

The additional investment data time profiles can only be indexed over strategic periods, not operational periods.

#### [[Investment data for single capacities](@extref EnergyModelsBase.SingleInvData)](@id man-field_info-emi-invdata-invdata)

Investment data for single capacities are used for the majority of the nodes and all transmission modes.
In this case, we only have a single capacity.

- **`invest_capacity_CAPEX`**-(*`capex`*) is the capital expenditure for the capacity in a strategic period.
  It is a relative value to the capacity.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_capacity_max_installed`**-(*`max_inst`*) is the maximum possible installed capacity of the technology in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_capacity_investment_mode`**-(*`inv_mode`*): Type of the investment, see *[Investment Modes](@extref EnergyModelsInvestments lib-pub-inv_mode)*
  The elements of the array correspond to the types of `Investment` as defined in `INVTYPE_MAP`.\
  The currently implemented strings are `Binary`, `Discrete`, `Continuous`, `SemiContinuous`, `SemiContinuousOffset`, and `Fixed`.
- **`invest_capacity_max_add`**-(*`max_add`*) is the maximum capacity addition in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment), and
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_capacity_min_add`**-(*`min_add`*) is the minimum capacity addition in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment), and
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_capacity_initial`**-(*`initial`*): Capacity already present as value or array.
- **`invest_capacity_add`**-(*`cap`*): Capacity addition on top of initial capacity in the case of `Fixed` or `Binary`. This must be a value or an array of increasing values. The addition is not cumulative from investment period to investment period.
- **`invest_capacity_increment`**-(*`increment`*) is the capacity increment used in the case of `Discrete`.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_capacity_CAPEX_offset`**-(*`capex_offset`*) is the offset for the investment cost.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_capacity_lifetime_mode`**-(*`life_mode`*): Type for how the lifetime is incorporated, see *[Lifetime Modes](@extref EnergyModelsInvestments lib-pub-life_mode)*.
  The elements of the array correspond to the types of `LifetimeMode` as defined in `LIFEMODE_MAP`.\
  The currently implemented strings are
  [`Unlimited`](@extref EnergyModelsInvestments.UnlimitedLife),
  [`Study`](@extref EnergyModelsInvestments.StudyLife),
  [`Period`](@extref EnergyModelsInvestments.PeriodLife), and
  [`Rolling`](@extref EnergyModelsInvestments.RollingLife).
- **`invest_capacity_lifetime`**-(*`lifetime`*): Duration/lifetime of the technology invested in each period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).

In the case of transmission investments, we can also incorporate distance independent capital expenditure parameters.
These parameters are given by

- **`invest_capacity_CAPEX_absolute`**-(*`-`*) is a distance independent contribution to the capital expenditure for the capacity in a strategic period.
  It is a relative value to the capacity.\
  It can be provided as a value (the same value in all periods) or an array.\
- **`invest_capacity_CAPEX_offset_absolute`**-(*`-`*) is a distance independent contribution to the offset for the investment cost.\
  It can be provided as a value (the same value in all periods) or an array.\
  It has only an impact when you use [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).

!!! danger "Using CSV files for capital expenditures for TransmissionMode"
    The string approach **cannot** be used for [`TransmissionMode`](@ref man-field_info-emg-tm) investments.
    The reason for this is the multiplication with a distance factor and the potential distance independent contribution.
    You will receive in this case a `MethodError: no method matching *(::String, ::Int64)`.

#### [[Investment data for `Storage`](@extref EnergyModelsBase.StorageInvData)](@id man-field_info-emi-invdata-invdatastorage)

`Storage` investments differ from other nodes and transmission modes as we have multiple capacities.
The [`RefStorage`](@extref EnergyModelsBase.RefStorage) node has both a storage charge and level capacity while other `Storage` nodes may as well have a discharge capacity.
`EnergyModelsInputs` supports this as well by changing `charge` or `level` to `discharge`.
You only have to specify the parameters for the capacity you want to have investments included.

!!! note "Available capacities"
    Not all nodes include all mentioned capacities.
    The available capacities are specified in the individual nodal pages.

!!! warning "Investments in a subset of capacities"
    If you want to limit the investments to, *e.g.*, only the level capacity, you cannot specify any field starting with `invest_charge_` or `invest_discharge_`.
    The reason for this limitation is that we identify whether investment data should be created for a capacity by comparing the available fields.

The following parameters are specified for the charge capacity:

- **`invest_charge_CAPEX`**-(*`capex`*) is the capital expenditure for the storage charge capacity in each strategic period.
  It is a relative value to the capacity.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_charge_max_installed`**-(*`max_inst`*) is the maximum possible installed storage charge capacity in each strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_charge_investment_mode`**-(*`inv_mode`*) is the type of the storage charge capacity investment, see *[Investment Modes](@extref EnergyModelsInvestments lib-pub-inv_mode)*
  The elements of the array correspond to the types of `Investment` as defined in `INVTYPE_MAP`.\
  The currently implemented strings are
  [`Binary`](@extref EnergyModelsInvestments.BinaryInvestment),
  [`Discrete`](@extref EnergyModelsInvestments.DiscreteInvestment),
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment),
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment), and
  [`Fixed`](@extref EnergyModelsInvestments.FixedInvestment).
- **`invest_charge_max_add`**-(*`max_add`*) is the maximum storage charge capacity addition in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment), and
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_charge_min_add`**-(*`min_add`*) is the minimum storage charge capacity addition in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment), and
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_charge_initial`**-(*`initial`*): Storage charge capacity already present as value or array.
- **`invest_charge_add`**-(*`cap`*): Storage charge capacity addition on top of initial storage charge capacity in the case of `Fixed` or `Binary`. This must be a value or an array of increasing values. The addition is not cumulative from investment period to investment period.
- **`invest_charge_increment`**-(*`increment`*) is the storage charge capacity increment used in the case of `Discrete`.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_charge_CAPEX_offset`**-(*`capex_offset`*) is the offset for the investment cost in the storage charge capacity.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_charge_lifetime_mode`**-(*`life_mode`*): Type for how the lifetime is incorporated for the storage charge capacity, see *[Lifetime Modes](@extref EnergyModelsInvestments lib-pub-life_mode)*.
  The elements of the array correspond to the types of `LifetimeMode` as defined in `LIFEMODE_MAP`.\
  The currently implemented strings are
  [`Unlimited`](@extref EnergyModelsInvestments.UnlimitedLife),
  [`Study`](@extref EnergyModelsInvestments.StudyLife),
  [`Period`](@extref EnergyModelsInvestments.PeriodLife), and
  [`Rolling`](@extref EnergyModelsInvestments.RollingLife).
- **`invest_charge_lifetime`**-(*`lifetime`*): Duration/lifetime of the technology invested in each period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).

The following parameters are specified for the storage volume (level) capacity:

- **`invest_level_CAPEX`**-(*`capex`*) is the capital expenditure for the storage volume (level) in each strategic period.
  It is a relative value to the capacity.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_level_max_installed`**-(*`max_inst`*) is the maximum possible installed storage volume (level) of the technology in each strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_level_investment_mode`**-(*`inv_mode`*): Type of the storage volume (level) investment, see *[Investment Modes](@extref EnergyModelsInvestments lib-pub-inv_mode)*
  The elements of the array correspond to the types of `Investment` as defined in `INVTYPE_MAP`.\
  The currently implemented strings are
  [`Binary`](@extref EnergyModelsInvestments.BinaryInvestment),
  [`Discrete`](@extref EnergyModelsInvestments.DiscreteInvestment),
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment),
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment), and
  [`Fixed`](@extref EnergyModelsInvestments.FixedInvestment).
- **`invest_level_max_add`**-(*`max_add`*) is the maximum storage volume (level) addition in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment), and
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_level_min_add`**-(*`min_add`*) is the minimum storage volume (level) addition in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment), and
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_level_initial`**-(*`initial`*): Storage volume (level) already present as value or array.
- **`invest_level_add`**-(*`cap`*): Storage volume (level) addition on top of initial storage volume in the case of `Fixed` or `Binary`. This must be a value or an array of increasing values. The addition is not cumulative from investment period to investment period.
- **`invest_level_increment`**-(*`increment`*) is the storage volume (level) increment used in the case of `Discrete`.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_level_CAPEX_offset`**-(*`capex_offset`*) is the offset for the investment cost in the storage volume (level).\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_level_lifetime_mode`**-(*`life_mode`*): Type for how the lifetime is incorporated for the level capacity, see *[Lifetime Modes](@extref EnergyModelsInvestments lib-pub-life_mode)*.
  The elements of the array correspond to the types of `LifetimeMode` as defined in `LIFEMODE_MAP`.\
  The currently implemented strings are
  [`Unlimited`](@extref EnergyModelsInvestments.UnlimitedLife),
  [`Study`](@extref EnergyModelsInvestments.StudyLife),
  [`Period`](@extref EnergyModelsInvestments.PeriodLife), and
  [`Rolling`](@extref EnergyModelsInvestments.RollingLife).
- **`invest_level_lifetime`**-(*`lifetime`*): Duration/lifetime of the technology invested in each period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).

The following parameters are specified for the discharge capacity:

- **`invest_discharge_CAPEX`**-(*`capex`*) is the capital expenditure for the storage discharge capacity in each strategic period.
  It is a relative value to the capacity.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_discharge_max_installed`**-(*`max_inst`*) is the maximum possible installed storage discharge capacity in each strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_discharge_investment_mode`**-(*`inv_mode`*) is the type of the storage discharge capacity investment, see *[Investment Modes](@extref EnergyModelsInvestments lib-pub-inv_mode)*
  The elements of the array correspond to the types of `Investment` as defined in `INVTYPE_MAP`.\
  The currently implemented strings are
  [`Binary`](@extref EnergyModelsInvestments.BinaryInvestment),
  [`Discrete`](@extref EnergyModelsInvestments.DiscreteInvestment),
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment),
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment), and
  [`Fixed`](@extref EnergyModelsInvestments.FixedInvestment).
- **`invest_discharge_max_add`**-(*`max_add`*) is the maximum storage discharge capacity addition in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment), and
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_discharge_min_add`**-(*`min_add`*) is the minimum storage discharge capacity addition in a strategic period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for
  [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment),
  [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment), and
  [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_discharge_initial`**-(*`initial`*): Storage discharge capacity already present as value or array.
- **`invest_discharge_add`**-(*`cap`*): Storage discharge capacity addition on top of initial storage discharge capacity in the case of `Fixed` or `Binary`. This must be a value or an array of increasing values. The addition is not cumulative from investment period to investment period.
- **`invest_discharge_increment`**-(*`increment`*) is the storage discharge capacity increment used in the case of `Discrete`.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`invest_discharge_CAPEX_offset`**-(*`capex_offset`*) is the offset for the investment cost in the storage discharge capacity.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).\
  It is required for [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment).
- **`invest_discharge_lifetime_mode`**-(*`life_mode`*): Type for how the lifetime is incorporated for the storage discharge capacity, see *[Lifetime Modes](@extref EnergyModelsInvestments lib-pub-life_mode)*.
  The elements of the array correspond to the types of `LifetimeMode` as defined in `LIFEMODE_MAP`.\
  The currently implemented strings are
  [`Unlimited`](@extref EnergyModelsInvestments.UnlimitedLife),
  [`Study`](@extref EnergyModelsInvestments.StudyLife),
  [`Period`](@extref EnergyModelsInvestments.PeriodLife), and
  [`Rolling`](@extref EnergyModelsInvestments.RollingLife).
- **`invest_discharge_lifetime`**-(*`lifetime`*): Duration/lifetime of the technology invested in each period.\
  It can be provided as a value (the same value in all periods), an array, or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
