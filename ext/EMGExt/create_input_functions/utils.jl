"""
    EMG.get_areas(system::INP.SystemGeo)

Returns the vector of areas of the INP.SystemGeo `system`.
"""
EMG.get_areas(system::INP.SystemGeo) =
    filter(el -> isa(el, Vector{<:Area}), INP.get_elements_vec(system))[1]

"""
    INP._to_dict(::INP.SystemGeo, misc::Dict; inv_default_map::OrderedDict = OrderedDict())

Converts an `INP.SystemGeo` to a YAML representation.
The `misc` dictionary contains additional information for creating csv-files if needed.

The `inv_default_map` is used to check if the element is a default entry.
"""
function INP._to_dict(
    ::INP.SystemGeo,
    misc::Dict;
    inv_default_map::OrderedDict = OrderedDict(),
)
    yaml_data = OrderedDict(
        "Areas" => OrderedDict(
            area.id => INP._to_dict(area, misc; inv_default_map) for
            area ∈ EMG.get_areas(misc[:case])
        ),
        "Transmissions" => OrderedDict(
            "$(trans.from)-$(trans.to)" =>
                INP._to_dict(trans, misc; inv_default_map) for
            trans ∈ EMG.get_transmissions(misc[:case])
        ),
    )
    return yaml_data
end

"""
    INP._to_dict(node::Area, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
    INP._to_dict(node::Transmission, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
    INP._to_dict(mode::TransmissionMode, misc::Dict; inv_default_map::OrderedDict = OrderedDict())

Converts an `Area`, `Transmission` or a `TransmissionMode` to a YAML representation.
The `misc` dictionary contains additional information for creating csv-files if needed.
The `inv_default_map` is used to check if the element is a default entry.
"""
function INP._to_dict(
    area::Area,
    misc::Dict;
    inv_default_map::OrderedDict = OrderedDict(),
)
    yaml_data = OrderedDict()
    yaml_data["type"] = nameof(typeof(area))

    push!(misc[:nested_field], string(area.id))
    for (key, fun) ∈ INP.input_map(area)
        push!(misc[:nested_field], string(key))
        yaml_data[key] = INP.extract_values(fun(area), misc)
        pop!(misc[:nested_field])
    end
    pop!(misc[:nested_field])

    # Add the type field (or an anchor if it's a default entry)
    case = misc[:case]
    area_nodes, area_links = nodes_in_area(area, get_links(case))

    INP.add_techs_and_links!(yaml_data, area_nodes, area_links, misc, inv_default_map)

    return yaml_data
end
function INP._to_dict(
    trans::Transmission,
    misc::Dict;
    inv_default_map::OrderedDict = OrderedDict(),
)
    yaml_data::OrderedDict{Symbol,Any} = OrderedDict(
        :from => EMG.name(trans.from),
        :to => EMG.name(trans.to),
    )

    # Add the type field (or an anchor if it's a default entry)
    yaml_data[:modes] = OrderedDict(
        mode.id => INP._to_dict(mode, misc; inv_default_map) for mode ∈ modes(trans)
    )

    return yaml_data
end
function INP._to_dict(
    mode::TransmissionMode,
    misc::Dict;
    inv_default_map::OrderedDict = OrderedDict(),
)
    yaml_data = OrderedDict()

    # Add the type field (or an anchor if it's a default entry)
    INP.add_anchor!(yaml_data, mode, inv_default_map)

    push!(misc[:nested_field], string(mode.id))
    INP.add_fields_input_map!(yaml_data, mode, mode, misc, inv_default_map)

    # Add data fields (if any)
    INP.add_data!(yaml_data, mode, misc, inv_default_map)

    pop!(misc[:nested_field])

    return yaml_data
end
