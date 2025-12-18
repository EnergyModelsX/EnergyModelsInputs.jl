"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::DHPipe)

Add additional fields to the map for a `::DHPipe` (compared to `Link`).
"""
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::DHPipe)
    map["formulation"] = x -> nameof(typeof(formulation(x)))
    map["capacity"] = capacity
    map["pipeline_length"] = EMHeat.pipe_length
    map["pipeline_loss_factor"] = EMHeat.pipe_loss_factor
    map["temperature_ground"] = EMHeat.t_ground
    map["resource_heat"] = EMHeat.resource_heat
end
