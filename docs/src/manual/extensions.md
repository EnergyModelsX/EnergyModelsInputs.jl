# [Field names](@id man-ext)

Extentions should be located in the package that wishes to be compatible with `EnergyModelsInputs`. However, before the package is registered and made open externally, the support of some additional package is temporarily implemented here.

## [[`EnergyModelsRenewableProducers`](https://energymodelsx.github.io/EnergyModelsRenewableProducers.jl/) input](@id man-ext-EMRP)

The extention adds support for the node types defined in `EnergyModelsRenewableProducers`: `NonDisRES`, `HydroStor` and `PumpedHydroStor`.
The field information for those types are given below.

### [[NonDisRES](@extref EnergyModelsRenewableProducers nodes-nondisres)](@id man-ext-EMRP-NonDisRES)

The individual fields of a `NonDisRES` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-nondisres)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here  `NonDisRES`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`profile`**-(*`profile`*) is a capacity factor.
  It is used as a multiplier to the installed capacity to represent the maximum actual capacity in each operational period.
  The profile should be provided as `OperationalProfile` or at least as `RepresentativeProfile` to account for variations.
  In addition, all values must be in the range [0, 1].
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*); but the use of a string is expected.
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion value
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of `ExtraData` as defined in `EXTRADATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for single capacities](@ref man-field_info-emi-invdata-invdata)* and *[Additional emission data](@ref man-field_info-emb-emdata)*.\
  The currently implemented strings are `EmissionsData` and `InvestmentData` (if `EnergyModelsInvestments` is loaded).

### [[Hydro Storage Nodes](@extref EnergyModelsRenewableProducers nodes-hydro_power)](@id man-ext-EMRP-HydroStorNodes)

#### [HydroStor](@id man-ext-EMRP-HydroStorNodes-HydroStor)

The individual fields of a `HydroStor` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-hydro_power)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here  `RefStorage`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
- **`discharge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the discharge capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_initial`**-(*`stor_res`*) is the amount of electricity stored in the reservoir at the beginning of each strategic period as a fraction of the installed storage capacity.\
  All values have to be in the range [0,1].
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_inflow`**-(*`stor_res`*) is the potential electricity flowing into the reservoir in each operational period.
  It is depending on rivers flowing into the reservoir or rainfall.
  The inflow has to be able, in combination with the initial level, to provide the required minimum level in the first operational period of each strategic period.
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_min`**-(*`stor_res`*) is a lower bound on the usage of the storage node in each operational period.\
  This lower bound can be enforced by regulators to maintain a minimum amount of available stored electricity.
  The current implementation does not allow for a violation of the constraint, although this can be implemented in a latter stage.
  All values have to be in the range [0,1].
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`stored_resource`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`output`*) are the stored (input) `Resource`s and corresponding conversion value
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion value
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of `ExtraData` as defined in `EXTRADATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).

The following parameters are optional and depend on the chosen `level_parameters_type` and `discharge_parameters_type`.

- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*). for the level capacity.

- **`discharge_capacity`**-(*`capacity`*) is the installed hydropower discharge capacity.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*). for the storage charge capacity.

#### [PumpedHydroStor](@id man-ext-EMRP-HydroStorNodes-PumpedHydroStor)

The individual fields of a `PumpedHydroStor` node are described in more detail in the *[documentation of `EnergyModelsRenewableProducers`](@extref EnergyModelsRenewableProducers nodes-hydro_power)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here  `RefStorage`.
- **`storage_behavior`**-(*`-`*): the storage behaviour, see *[Storage Behavior](@extref EnergyModelsBase lib-pub-nodes-stor_behav)*. They are defined in `STORAGEBEHAVIOR_MAP`.\
  The currently implemented strings are
  [`AccumulatingEmissions`](@extref EnergyModelsBase.AccumulatingEmissions),
  [`CyclicRepresentative`](@extref EnergyModelsBase.CyclicRepresentative), and
  [`CyclicStrategic`](@extref EnergyModelsBase.CyclicStrategic).
  !!! note
      The node is designed to work with the cyclic storage behaviors if you use a multi horizon approach.
      `AccumulatingEmissions` should not be used in combination with this node.
- **`charge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the charge capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
- **`level_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the level capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
- **`discharge_parameters_type`**-(*`-`*) are the *[type of parameters](@extref EnergyModelsBase lib-pub-nodes-stor_par)* to include for the discharge capacity of the hydro reservoir node. They are defined in `STORAGEPARAMETERS_MAP`.\
  The currently implemented strings are
  [`StorCapOpex`](@extref EnergyModelsBase.StorCapOpex),
  [`StorCap`](@extref EnergyModelsBase.StorCap),
  [`StorCapOpexVar`](@extref EnergyModelsBase.StorCapOpexVar),
  [`StorCapOpexFixed`](@extref EnergyModelsBase.StorCapOpexFixed), and
  [`StorOpexVar`](@extref EnergyModelsBase.StorOpexVar).
- **`level_capacity`**-(*`capacity`*) is the installed storage capacity, that is, *e.g.*, energy or mass.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_initial`**-(*`stor_res`*) is the amount of electricity stored in the reservoir at the beginning of each strategic period as a fraction of the installed storage capacity.\
  All values have to be in the range [0,1].
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_inflow`**-(*`stor_res`*) is the potential electricity flowing into the reservoir in each operational period.
  It is depending on rivers flowing into the reservoir or rainfall.
  The inflow has to be able, in combination with the initial level, to provide the required minimum level in the first operational period of each strategic period.
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_min`**-(*`stor_res`*) is a lower bound on the usage of the storage node in each operational period.\
  This lower bound can be enforced by regulators to maintain a minimum amount of available stored electricity.
  The current implementation does not allow for a violation of the constraint, although this can be implemented in a latter stage.
  All values have to be in the range [0,1].
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`stored_resource`**-(*`stor_res`*) is the stored `Resource`'s id.
- **`input`**-(*`output`*) are the stored (input) `Resource`s and corresponding conversion value
- **`output`**-(*`output`*) are the generated (output) `Resource`s and corresponding conversion value
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of `ExtraData` as defined in `EXTRADATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[Investment data for `Storage`](@ref man-field_info-emi-invdata-invdatastorage)*.
  The currently implemented string is `StorageInvestmentData` (if `EnergyModelsInvestments` is loaded).

The following parameters are optional and depend on the chosen `level_parameters_type`, `discharge_parameters_type` and `charge_parameters_type`.

- **`charge_capacity`**-(*`capacity`*) is the installed hydropower charge capacity.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`charge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`charge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*). for the storage charge capacity.
- **`level_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`level_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*). for the level capacity.
- **`discharge_capacity`**-(*`capacity`*) is the installed hydropower discharge capacity.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit stored.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`discharge_OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*). for the storage charge capacity.
