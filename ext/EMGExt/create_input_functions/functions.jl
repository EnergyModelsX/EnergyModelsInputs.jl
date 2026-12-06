"""
    EMInp.create_case_file(
        case_system::EMInp.SystemGeo,
        folder::String,
        casename::String,
        misc::Dict,
        inv_default_map::OrderedDict,
    )

Creates a case file, `casename.yml`, for the given `case` in the specified `folder`.
The `misc` dictionary contains additional information for creating csv-files if needed.

The `inv_default_map` is used to check if the element is a default entry.
"""
function EMInp.create_case_file(
    case_system::EMInp.SystemGeo,
    folder::String,
    casename::String,
    misc::Dict,
    inv_default_map::OrderedDict,
)
    # Create transmission_modes.yml file
    default_map = misc[:default_map]
    default_entries = keys(default_map)
    modes_dict = OrderedDict()
    for dict ∈ default_entries
        if isa(dict["element"], Union{TransmissionMode})
            modes_dict[dict["id"]] = EMInp._to_dict(dict["element"], misc)
        end
    end
    yaml_string = isempty(modes_dict) ? "" : YAML.write(modes_dict)

    # Add YAML anchors to be used in the case_geo.yml file
    yaml_string = EMInp.add_anchor_to_yaml_string(yaml_string, default_map)

    filename = joinpath(folder, "transmission_modes.yml")
    @info "Writing $filename"
    open(filename, "w") do io
        write(io, EMInp.add_empty_lines(yaml_string; level_threshold=1))
    end

    # Create regions.yml file
    regions_dict = OrderedDict()
    for dict ∈ default_entries
        if isa(dict["element"], Union{Area,Transmission})
            case = misc[:case]
            area_nodes, area_links = nodes_in_area(dict["element"], get_links(case))
            if endswith(dict["anchor"], "_techs")
                regions_dict[dict["id"]] = OrderedDict(
                    node.id => EMInp._to_dict(node, misc; inv_default_map) for
                    node ∈ area_nodes
                )
            elseif endswith(dict["anchor"], "_links")
                regions_dict[dict["id"]] = OrderedDict(
                    link.id => EMInp._to_dict(link, misc; inv_default_map) for
                    link ∈ area_links
                )
            end
        end
    end
    yaml_string = isempty(regions_dict) ? "" : YAML.write(regions_dict)
    yaml_string = EMInp.unquote_merge_keys(yaml_string)

    # Add YAML anchors to be used in the case_geo.yml file
    yaml_string = EMInp.add_anchor_to_yaml_string(yaml_string, default_map)

    filename = joinpath(folder, "regions.yml")
    @info "Writing $filename"
    open(filename, "w") do io
        write(io, EMInp.add_empty_lines(yaml_string; level_threshold=1))
    end

    case_base = EMInp._to_dict(case_system, misc; inv_default_map)

    yaml_string = EMInp.unquote_merge_keys(YAML.write(case_base))
    filename = joinpath(folder, casename * ".yml")
    @info "Writing $filename"
    open(filename, "w") do io
        write(io, EMInp.add_empty_lines(yaml_string; level_threshold=1))
    end
end
