"""
    EMInp.input_map(::ResourceHeat)

Create a map of functions that can be used to generate the fields of a `ResourceHeat`.
"""
function EMInp.input_map(::ResourceHeat)
    return OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "temperature_supply" => EMHeat.t_supply,
        "temperature_return" => EMHeat.t_return,
    )
end
