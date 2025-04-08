# [[`EnergyModelsHydrogen`](https://energymodelsx.github.io/EnergyModelsHydrogen.jl/) input](@id ext-EMH2)

The extension adds support for the node types defined in `EnergyModelsHydrogen`: `SimpleElectrolyzer` and `Electrolyzer`.
The field information for those types are given below.

## [[Electrolyzer nodes](@extref EnergyModelsHydrogen nodes-elec)](@id ext-EMH2-nodes-elec)

The individual fields of [`Electrolyzer`](@extref EnergyModelsHydrogen.Electrolyzer) and [`SimpleElectrolyzer`](@extref EnergyModelsHydrogen.SimpleElectrolyzer) nodes are described in more detail in the *[documentation of `EnergyModelsHydrogen`](@extref EnergyModelsHydrogen nodes-elec)*.
These fields are identiccal.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `SimpleElectrolyzer` or `Electrolyzer`.
- **`load_limits_type`**-(*`-`*) is the use type for the load limits.
  The type is defined in `LOAD_MAP`.\
  The currently implemented string is
  [`LoadLimits`](@extref EnergyModelsHydrogen.LoadLimits) corresponding to both an upper and a lower limit.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operational expense.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`input`**-(*`input`*) are the ids of input `Resource`s and corresponding conversion values.
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of `ExtraData` as defined in `EXTRADATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Emission data is not allowed for this node type.\
  The currently implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded).
- **`minimum_load`**-(*`min`* of the `LoadLimit` type) is the minimum load at which the electrolyzer unit must operate.
  As an alternative, the electrolyzer can also be turned off entirely.
- **`maximum_load`**-(*`max`* of the `LoadLimit` type) is the maximum load at which the electrolyzer unit can operate.
- **`degradation_rate`**-(*`degradation_rate`*) is the degradation rate of the electrolyzer stack in %/1000h.
- **`stack_replacement_cost`**-(*`stack_replacement_cost`*) is the relative cost for replacing the electrolyzer stack.\
  It can be provided as value (the same value in all periods), array (should only be used for strategic period variations), or string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`stack_lifetime`**-(*`stack_lifetime`*) is the lifetime of the electrolyzer stack.
