"""
    EMG.get_areas(system::EMInp.SystemGeo)

Returns the vector of areas of the EMInp.SystemGeo `system`.
"""
EMG.get_areas(system::EMInp.SystemGeo) =
    filter(el -> isa(el, Vector{<:Area}), EMInp.get_elements_vec(system))[1]

"""
    EMInp.is_written(::Area)
    EMInp.is_written(::Transmission)

`Area`s and `Transmission` corridors are written to the input files.
"""
EMInp.is_written(::Area) = true
EMInp.is_written(::Transmission) = true

"""
    EMInp._to_dict(::EMInp.SystemGeo, misc::Dict; inv_default_map::OrderedDict = OrderedDict())

Converts an `EMInp.SystemGeo` to a YAML representation.
The `misc` dictionary contains additional information for creating csv-files if needed.

The `inv_default_map` is used to check if the element is a default entry.
"""
function EMInp._to_dict(
    ::EMInp.SystemGeo,
    misc::Dict;
    inv_default_map::OrderedDict=OrderedDict(),
)
    yaml_data = OrderedDict(
        "areas" => OrderedDict(
            area.id => EMInp._to_dict(area, misc; inv_default_map) for
            area ∈ EMG.get_areas(misc[:case])
        ),
        "transmissions" => OrderedDict(
            "$(trans.from)-$(trans.to)" =>
                EMInp._to_dict(trans, misc; inv_default_map) for
            trans ∈ EMG.get_transmissions(misc[:case])
        ),
    )
    return yaml_data
end

"""
    EMInp._to_dict(area::Area, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
    EMInp._to_dict(trans::Transmission, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
    EMInp._to_dict(mode::TransmissionMode, misc::Dict; inv_default_map::OrderedDict = OrderedDict())

Converts an `Area`, `Transmission` or a `TransmissionMode` to a YAML representation.
The `misc` dictionary contains additional information for creating csv-files if needed.
The `inv_default_map` is used to check if the element is a default entry.
"""
function EMInp._to_dict(
    area::Area,
    misc::Dict;
    inv_default_map::OrderedDict=OrderedDict(),
)
    yaml_data = OrderedDict()
    yaml_data["type"] = nameof(typeof(area))

    push!(misc[:nested_field], string(area.id))
    for (key, fun) ∈ EMInp.input_map(area)
        push!(misc[:nested_field], string(key))
        yaml_data[key] = EMInp.extract_values(fun(area), misc)
        pop!(misc[:nested_field])
    end
    pop!(misc[:nested_field])

    # Add the type field (or an anchor if it's a default entry)
    case = misc[:case]
    area_nodes, area_links = nodes_in_area(area, get_links(case))

    EMInp.add_techs_and_links!(yaml_data, area_nodes, area_links, misc, inv_default_map)

    return yaml_data
end
function EMInp._to_dict(
    trans::Transmission,
    misc::Dict;
    inv_default_map::OrderedDict=OrderedDict(),
)
    yaml_data::OrderedDict{Symbol,Any} = OrderedDict(
        :from => EMG.name(trans.from),
        :to => EMG.name(trans.to),
    )

    # Add the type field (or an anchor if it's a default entry)
    yaml_data[:modes] = OrderedDict(
        mode.id => EMInp._to_dict(mode, misc; inv_default_map) for mode ∈ modes(trans)
    )

    return yaml_data
end
function EMInp._to_dict(
    mode::TransmissionMode,
    misc::Dict;
    inv_default_map::OrderedDict=OrderedDict(),
)
    yaml_data = OrderedDict()

    # Add the type field (or an anchor if it's a default entry)
    EMInp.add_anchor!(yaml_data, mode, inv_default_map)

    push!(misc[:nested_field], string(mode.id))
    EMInp.add_fields_input_map!(yaml_data, mode, mode, misc, inv_default_map)

    # Add data fields (if any)
    EMInp.add_data!(yaml_data, mode, misc, inv_default_map)

    pop!(misc[:nested_field])

    return yaml_data
end
