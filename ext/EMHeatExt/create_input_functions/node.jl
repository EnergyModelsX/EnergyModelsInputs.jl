"""
    INP.input_map(node::HeatPump)

Create a map of functions that can be used to generate the fields of a `HeatPump`.
"""
function INP.input_map(node::HeatPump)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
    )
    INP.add_capacity_field!(map, node)
    INP.add_opex_fields!(map, node)
    map["minimum_load"] = x -> x.cap_lower_bound
    map["temperature_source"] = EMHeat.t_source
    map["temperature_sink"] = EMHeat.t_sink
    map["carnot_efficiency"] = EMHeat.eff_carnot
    map["heat_resource"] = EMHeat.heat_in_resource
    map["driving_force_resource"] = EMHeat.driving_force_resource
    map["output"] = INP.output_dict

    return map
end

"""
    INP.add_additional_fields!(map::OrderedDict{String,Any}, node::ThermalEnergyStorage)

Add additional fields to the map for a `ThermalEnergyStorage`.
"""
function INP.add_additional_fields!(
    map::OrderedDict{String,Any},
    ::ThermalEnergyStorage,
)
    map["heat_loss_factor"] = EMHeat.heat_loss_factor
end
