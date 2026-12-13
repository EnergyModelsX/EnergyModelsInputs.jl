"""
    input_dict(node::EMB.Node)

Return the input of a node if it has one, otherwise return `nothing`.
"""
input_dict(node::EMB.Node) = has_input(node) ? node.input : nothing

"""
    output_dict(node::EMB.Node)

Return the output of a node if it has one, otherwise return `nothing`.
"""
output_dict(node::EMB.Node) = has_output(node) ? node.output : nothing

"""
    input_map(node::EMB.Node)
    input_map(node::Availability)
    input_map(node::Sink)
    input_map(node::Storage)

Create a map of functions that can be used to generate the fields of a `EMB.Node`.
"""
function input_map(node::EMB.Node)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
    )
    if has_capacity(node)
        add_capacity_field!(map, node)
    end
    if has_opex(node)
        add_opex_fields!(map, node)
    end
    if has_input(node)
        map["input"] = input_dict
    end
    if has_output(node)
        map["output"] = output_dict
    end

    add_additional_fields!(map, node)

    return map
end
function input_map(node::Availability)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "resources" => inputs,
    )

    add_additional_fields!(map, node)

    return map
end
function input_map(node::Sink)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
    )
    if has_capacity(node)
        add_capacity_field!(map, node)
    end
    map["penalty_surplus"] = surplus_penalty
    map["penalty_deficit"] = deficit_penalty
    if has_input(node)
        map["input"] = input_dict
    end

    add_additional_fields!(map, node)

    return map
end
function input_map(node::Storage)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "storage_behavior" =>
            x -> nameof(Base.unwrap_unionall(typeof(x)).parameters[1]),
    )
    if has_charge(node)
        map["charge_parameters_type"] = x -> nameof(typeof(charge(x)))
        if EMB.has_charge_cap(node)
            map["charge_capacity"] = x -> capacity(charge(x))
        end
        if EMB.has_charge_OPEX_var(node)
            map["charge_OPEX_variable"] = x -> opex_var(charge(x))
        end
        if EMB.has_charge_OPEX_fixed(node)
            map["charge_OPEX_fixed"] = x -> opex_fixed(charge(x))
        end
    end
    map["level_parameters_type"] = x -> nameof(typeof(level(x)))
    map["level_capacity"] = x -> capacity(level(x))
    if EMB.has_level_OPEX_var(node)
        map["level_OPEX_variable"] = x -> opex_var(level(x))
    end
    if EMB.has_level_OPEX_fixed(node)
        map["level_OPEX_fixed"] = x -> opex_fixed(level(x))
    end
    if has_discharge(node)
        map["discharge_parameters_type"] = x -> nameof(typeof(discharge(x)))
        if EMB.has_discharge_cap(node)
            map["discharge_capacity"] = x -> capacity(discharge(x))
        end
        if EMB.has_discharge_OPEX_var(node)
            map["discharge_OPEX_variable"] = x -> opex_var(discharge(x))
        end
        if EMB.has_discharge_OPEX_fixed(node)
            map["discharge_OPEX_fixed"] = x -> opex_fixed(discharge(x))
        end
    end
    map["resource_stored"] = x -> storage_resource(x)
    if has_input(node)
        map["input"] = input_dict
    end
    if has_output(node)
        map["output"] = output_dict
    end
    add_additional_fields!(map, node)

    return map
end

"""
    add_additional_fields!(map::OrderedDict{String,Any}, ::Any)

Add additional fields to the map for a given type. This function can be used for
multiple dispatch when extending the package when a node maintains the standard fields but
adds new ones.
"""
add_additional_fields!(::OrderedDict{String,Any}, ::Any) = nothing

"""
    add_capacity_field!(map::OrderedDict{String,Any}, ::Any)

Add a capacity field to the map for a given node type. This function should not be utilized
for [`Storage`](@extref EnergyModelsBase.Storage) nodes!
"""
function add_capacity_field!(map::OrderedDict{String,Any}, ::Any)
    map["capacity"] = capacity
end

"""
    add_opex_fields!(map::OrderedDict{String,Any}, ::Any)

Add OPEX fields to the map for a given node type. This function should not be utilized for
[`Storage`](@extref EnergyModelsBase.Storage) nodes!
"""
function add_opex_fields!(map::OrderedDict{String,Any}, ::Any)
    map["OPEX_variable"] = opex_var
    map["OPEX_fixed"] = opex_fixed
end
