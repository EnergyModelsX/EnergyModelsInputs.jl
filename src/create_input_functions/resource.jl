"""
    input_map(::EMB.Resource)

Create a map of functions that can be used to generate the fields of a `EMB.Resource`.
"""
function input_map(::EMB.Resource)
    return OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "co2_intensity" => x -> co2_int(x),
    )
end
