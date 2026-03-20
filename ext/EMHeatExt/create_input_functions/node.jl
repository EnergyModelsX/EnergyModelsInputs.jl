"""
    EMInp.input_map(node::HeatPump)

Create a map of functions that can be used to generate the fields of a `HeatPump`.
"""
function EMInp.input_map(node::HeatPump)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
    )
    EMInp.add_capacity_field!(map, node)
    EMInp.add_opex_fields!(map, node)
    map["minimum_load"] = x -> x.cap_lower_bound
    map["temperature_source"] = EMHeat.t_source
    map["temperature_sink"] = EMHeat.t_sink
    map["carnot_efficiency"] = EMHeat.eff_carnot
    map["resource_heat"] = EMHeat.heat_in_resource
    map["resource_driving_force"] = EMHeat.driving_force_resource
    map["output"] = EMInp.output_dict

    return map
end

"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, node::ThermalEnergyStorage)

Add additional fields to the map for a `ThermalEnergyStorage`.
"""
function EMInp.add_additional_fields!(
    map::OrderedDict{String,Any},
    ::ThermalEnergyStorage,
)
    map["heat_loss_factor"] = EMHeat.heat_loss_factor
end

"""
    EMInp.input_map(node::BoundRateTES)

Create a map of functions that can be used to generate the fields of a `BoundRateTES`.
"""
function EMInp.input_map(node::BoundRateTES)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "storage_behavior" =>
            x -> nameof(Base.unwrap_unionall(typeof(x)).parameters[1]),
    )
    map["level_parameters_type"] = x -> typeof(level(x))
    map["level_capacity"] = x -> capacity(level(x))
    if EMB.has_level_OPEX_var(node)
        map["level_OPEX_variable"] = x -> opex_var(level(x))
    end
    if EMB.has_level_OPEX_fixed(node)
        map["level_OPEX_fixed"] = x -> opex_fixed(level(x))
    end
    map["resource_stored"] = x -> storage_resource(x)
    if has_input(node)
        map["input"] = EMInp.input_dict
    end
    if has_output(node)
        map["output"] = EMInp.output_dict
    end
    map["charge_to_level_capacity_ratio"] = EMHeat.level_charge
    map["discharge_to_level_capacity_ratio"] = EMHeat.level_discharge

    return map
end
