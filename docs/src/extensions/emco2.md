# [[`EnergyModelsCO2`](https://energymodelsx.github.io/EnergyModelsCO2.jl/) input](@id ext-EMCO2)

The extension adds support for the node types defined in `EnergyModelsCO2`: `CO2Source`, `CO2Storage`, `RefNetworkNodeRetrofit`, and `CCSRetroFit`.
The field information for those types are given below.

## [[CO2Source](@extref EnergyModelsCO2 nodes-co2_source)](@id ext-EMCO2-co2_source)

The individual fields of a [`CO2Source`](@extref EnergyModelsCO2.CO2Source) node are described in more detail in the *[documentation of `EnergyModelsCO2`](@extref EnergyModelsCO2 nodes-co2_source)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here  `CO2Source`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Emission data is not allowed for this node type.\
  The currently implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded).

!!! tip "Fields"
    `CO2Source` nodes have the same fields as `RefSource` nodes, as described *[on the corresponding page](@ref man-field_info-emb-node-RefSource).
    The difference is that a `CO2Source` allows for CO₂ as output.

## [[CO2Storage](@extref EnergyModelsCO2 nodes-co2_storage)](@id ext-EMCO2-co2_storage)

The individual fields of a [`CO2Storage`](@extref EnergyModelsCO2.CO2Storage) node are described in more detail in the *[documentation of `EnergyModelsCO2`](@extref EnergyModelsCO2 nodes-co2_storage)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `CO2Storage`.
- **`charge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the charge capacity of the CO₂ storage node.
  They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the CO₂ storage  node.
  They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar), and
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed).
  !!! warning "Parameter types"
      `CO2Storage` nodes require the specification of a capacity for both the charge and level parameters.
      Hence, [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar) cannot be used
- **`charge_capacity`**-(*`capacity`*) is the installed CO₂ storage charge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`resource_stored`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`output`*) are the stored (input) `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).

The following parameters are optional and depend on the chosen `level_parameters_type` and `discharge_parameters_type`.

- **`charge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense for charging the storage node.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`charge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the charge capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*). for the storage charge capacity.
- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense related to the level capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*). for the level capacity.

!!! warning "StorageBehavior"
    `CO2Storage` nodes do not allow for specifying a `StorageBehavior`.
    They are utilizing [`AccumulatingStrategic`](@extref EnergyModelsCO2.AccumulatingStrategic) through an internal constructor in the current design.

## [[CO2 retrofit nodes](@extref EnergyModelsCO2 nodes-CCS_retrofit)](@id ext-EMCO2-CCS_retrofit)

The individual fields of a [`RefNetworkNodeRetrofit`](@extref EnergyModelsCO2.RefNetworkNodeRetrofit) and [`CCSRetroFit`](@extref EnergyModelsCO2.CCSRetroFit) node are described in more detail in the *[documentation of `EnergyModelsCO2`](@extref EnergyModelsCO2 nodes-CCS_retrofit)*.
The fields are the same for both node types.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here  `RefNetworkNode`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`input`**-(*`input`*) are the input `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion values.
- **`resource_co2_proxy`**-(*`co2_proxy`) is the proxy resource used for CO₂ to avoid problems.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of [`ExtensionData`](@extref EnergyModelsBase.ExtensionData) as defined in `EXTDATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)* and *[additional emission data](@ref man-field_info-emb-emdata)*.\
  The currently implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded).

!!! note "Usable `EmissionsData`"
    Both nodes require the utilization of [`CaptureData`](@extref EnergyModelsBase lib-pub-mod_data-data-types).
    `EnergyModelsCO2` introduces an additional data type called [`CaptureFlueGas`](@extref EnergyModelsCO2.CaptureFlueGas) for [`CCSRetroFit`](@extref EnergyModelsCO2.CCSRetroFit) in which only the CO₂ proxy resource is captured.
    It can be used with the value `CaptureFlueGas` in the field **`emissions_type`** as described in the section *[additional emission data](@ref man-field_info-emb-emdata)*.
