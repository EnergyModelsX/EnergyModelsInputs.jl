# [[`EnergyModelsHeat`](https://energymodelsx.github.io/EnergyModelsHeat.jl/) input](@id ext-EMHeat)

The extension adds support for the resource and node types defined in `EnergyModelsHeat`: `ResourceHeat` and `HeatPump`.

## [[ResourceHeat](@extref EnergyModelsHeat resources-ResourceHeat)](@id ext-EMHeat-resources-ResourceHeat)

The individual fields of a [`ResourceHeat`](@extref EnergyModelsHeat.ResourceHeat) is are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat resources-ResourceHeat)*.

- **`type`**-(*`-`*) is the used type of the `Resource` with the composite type name, here `ResourceHeat`.
- **`temperature_supply`**-(*`t_supply`*) is the the supply tempreature of the heat resource.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`temperature_return`**-(*`t_return`*) is the the return tempreature of the heat resource.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).

## [[HeatPump](@extref EnergyModelsHeat nodes-HeatPump)](@id ext-EMHeat-nodes-HeatPump)

The individual fields of [`HeatPump`](@extref EnergyModelsHeat.HeatPump) nodes are described in more detail in the *[documentation of `EnergyModelsHeat`](@extref EnergyModelsHeat nodes-HeatPump)*.

- **`type`**-(*`-`*) is the used type of `Node` with the composite type name, here `HeatPump`.
- **`capacity`**-(*`cap`*) is the installed capacity.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`minimum_load`**-(*`cap_lower_bound`*) is the minimum load at which the heat pump unit must operate.
  It cannot be turned off, if specified with a value larger than 0.
- **`temperature_source`**-(*`t_source`*) is the temperature of the source of the heat pump as specified by `input_heat`.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`temperature_sink`**-(*`t_sink`*) is the temperature of the sink of the heat pump as specified by `output`.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`carnot_efficiency`**-(*`eff_carnot`*) is the Carnot efficiency of the process.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`input_heat`**-(*`input_heat`*) is the id of the input heat `Resource`.
- **`input_driving_force`**-(*`driving_force`*) is the id of the driving force `Resource`.
  In general, the driving force corresponds to electricity.
- **`OPEX_variable`**-(*`opex_var`*) is the variable operating expense per energy unit produced.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`OPEX_fixed`**-(*`opex_fixed`*) is the fixed operating expense.\
  It can be provided as a value (the same value in all periods), an array (should only be used for strategic period variations), or a string (as outlined in the Section *[CSV files](@ref man-format-csv)*).
- **`output`**-(*`output`*) are the ids of the generated (output) `Resource`s and corresponding conversion values.
- **`additional_data`**-(*`data`*) is the additional data in an array. This array can be empty.
  The elements of the array correspond to the types of `ExtraData` as defined in `EXTRADATA_MAP`.
  If you add a value, you also have to add the corresponding lines as outlined in *[investment data for single capacities](@ref man-field_info-emi-invdata-invdata)*.
  Emission data is not allowed for this node type.\
  The currently implemented string is `InvestmentData` (if `EnergyModelsInvestments` is loaded).
