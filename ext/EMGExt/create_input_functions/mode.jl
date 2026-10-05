"""
    EMInp.input_map(mode::TransmissionMode)
    EMInp.input_map(mode::PipeMode)

Create a map of functions that can be used to generate the fields of a `TransmissionMode`.

!!! danger "cost_loss_type"
    The `cost_loss_type` field is always set to `:absolute` as it cannot be inferred from `mode`.
"""
function EMInp.input_map(mode::TransmissionMode)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "name" => x -> Symbol(x.id),
        "resource" => EMG.map_trans_resource,
        "capacity" => EMB.capacity,
        "loss" => EMG.loss,
    )
    if has_opex(mode)
        EMInp.add_opex_fields!(map, mode)
    end
    map["directions"] = directions
    map["cost_loss_type"] = _ -> :absolute
    return map
end
function EMInp.input_map(mode::PipeMode)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "name" => x -> Symbol(x.id),
        "inlet" => EMG.map_trans_resource,
        "outlet" => x -> x.outlet,
        "consuming" => x -> x.consuming,
        "consumption_rate" => EMG.consumption_rate,
        "capacity" => EMB.capacity,
        "loss" => EMG.loss,
    )
    if has_opex(mode)
        EMInp.add_opex_fields!(map, mode)
    end
    EMInp.add_additional_fields!(map, mode)
    return map
end

"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::PipeLinepackSimple)

Add additional fields to the map for a given mode type. This function can be used for
multiple dispatch when extending the package when a mode maintains the standard fields but
adds new ones.
"""
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::PipeLinepackSimple)
    map["energy_share"] = energy_share
end
