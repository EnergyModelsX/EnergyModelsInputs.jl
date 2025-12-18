"""
    EMInp.input_map(area::Area)

Create a map of functions that can be used to generate the fields of an `Area`.
"""
function EMInp.input_map(area::Area)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "name" => x -> Symbol(EMG.name(x)),
        "latitude" => x -> x.lat,
        "longitude" => x -> x.lon,
    )
    EMInp.add_additional_fields!(map, area)
    return map
end

"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::LimitedExchangeArea)

Add additional fields to the map for a `::LimitedExchangeArea` (compared to `Area`).
"""
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::LimitedExchangeArea)
    map["exchange_limit"] = EMG.exchange_limit
end
