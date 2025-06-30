"""
    input_map(link::Link)

Create a map of functions that can be used to generate the fields of a `Link`.
"""
function input_map(link::Link)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
    )

    add_additional_fields!(map, link)

    map["from"] = x -> Symbol(x.from.id)
    map["to"] = x -> Symbol(x.to.id)

    return map
end

"""
    add_additional_fields!(map::OrderedDict{String,Any}, ::Direct)

Add additional fields to the map for a `::Direct` (compared to `Link`).
"""
function add_additional_fields!(map::OrderedDict{String,Any}, ::Direct)
    map["formulation"] = x -> nameof(typeof(formulation(x)))
end
