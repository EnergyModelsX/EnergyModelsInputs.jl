"""
    add_empty_lines(yaml_text::String; level_threshold::Int64 = 1)

Adds empty lines to a YAML string `yaml_text` to separate blocks of indentations up to `level_threshold`.
"""
function add_empty_lines(yaml_text::String; level_threshold::Int64=1)
    lines = split(yaml_text, "\n")
    new_lines = String[]
    prev_level = -1

    for line ∈ lines
        # Skip empty lines (preserve them)
        if isempty(strip(line))
            push!(new_lines, line)
            continue
        end

        # Detect indentation
        indent = findfirst(!=(' '), line)
        indent = indent === nothing ? length(line) + 1 : indent
        level = div(indent - 1, 2)  # 2 spaces per indent

        # Insert empty line BEFORE a level 1 key IF previous line was a level 1 or deeper key
        if prev_level > level && level <= level_threshold
            push!(new_lines, "")  # insert exactly one empty line
        end

        push!(new_lines, line)
        prev_level = level
    end

    return join(new_lines, "\n")
end

"""
    _to_dict(node::EMB.Node, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
    _to_dict(link::Link, misc::Dict; inv_default_map::OrderedDict = OrderedDict())
    _to_dict(res::Resource, misc::Dict; inv_default_map::OrderedDict = OrderedDict())

Converts a `Node`, `Link` or a `Resource` to a YAML representation.
The `misc` dictionary contains additional information for creating csv-files if needed.
The `inv_default_map` is used to check if the element is a default entry.
"""
function _to_dict(
    node::EMB.Node,
    misc::Dict;
    inv_default_map::OrderedDict=OrderedDict(),
)
    yaml_data = OrderedDict()

    # Add the type field (or an anchor if it's a default entry)
    add_anchor!(yaml_data, node, inv_default_map)

    push!(misc[:nested_field], string(node.id))
    add_fields_input_map!(yaml_data, node, node, misc, inv_default_map)

    # Add data fields (if any)
    add_data!(yaml_data, node, misc, inv_default_map)

    pop!(misc[:nested_field])

    return yaml_data
end
function _to_dict(
    link::Link,
    misc::Dict;
    inv_default_map::OrderedDict=OrderedDict(),
)
    yaml_data = OrderedDict()

    # Add the type field (or an anchor if it's a default entry)
    add_anchor!(yaml_data, link, inv_default_map)

    push!(misc[:nested_field], string(link.id))
    add_fields_input_map!(yaml_data, link, link, misc, inv_default_map)

    # Add data fields (if any)
    add_data!(yaml_data, link, misc, inv_default_map)

    pop!(misc[:nested_field])

    return yaml_data
end
function _to_dict(
    res::Resource,
    misc::Dict;
    inv_default_map::OrderedDict=OrderedDict(),
)
    yaml_data = OrderedDict()

    # Add the type field (or an anchor if it's a default entry)
    add_anchor!(yaml_data, res, inv_default_map)

    push!(misc[:nested_field], string(res.id))
    add_fields_input_map!(yaml_data, res, res, misc, inv_default_map)
    pop!(misc[:nested_field])

    return yaml_data
end

"""
    add_data!(
        yaml_data::OrderedDict,
        element::Any,
        misc::Dict,
        inv_default_map::OrderedDict,
    )

Adds data fields to `yaml_data` for the given `element`.
"""
function add_data!(
    yaml_data::OrderedDict,
    element::Any,
    misc::Dict,
    inv_default_map::OrderedDict,
)
    if :data ∈ fieldnames(typeof(element))
        data = element.data
        additional_data_field =
            [Symbol(find_first_key(EXTDATA_MAP, v -> isa(d, v))) for d ∈ data]
        if !(
            element ∈ keys(inv_default_map)
            && haskey(inv_default_map[element]["element_data"], "additional_data")
            &&
            additional_data_field ==
            inv_default_map[element]["element_data"]["additional_data"]
        )
            yaml_data["additional_data"] = additional_data_field
        end
        for d ∈ data
            add_fields_input_map!(yaml_data, element, d, misc, inv_default_map)
        end
    end
end

"""
    _to_dict(system::AbstractSystem, misc::Dict; inv_default_map::OrderedDict = OrderedDict())

Converts an `AbstractSystem` to a YAML representation.
The `misc` dictionary contains additional information for creating csv-files if needed.

The `inv_default_map` is used to check if the element is a default entry.
"""
function _to_dict(
    system::AbstractSystem,
    misc::Dict;
    inv_default_map::OrderedDict=OrderedDict(),
)
    yaml_data = OrderedDict()
    add_techs_and_links!(
        yaml_data,
        get_nodes(system),
        get_links(system),
        misc,
        inv_default_map,
    )
    return yaml_data
end

"""
    add_techs_and_links!(
        yaml_data::OrderedDict,
        nodes::Vector{<:EMB.Node},
        links::Vector{<:Link},
        misc::Dict,
        inv_default_map::OrderedDict,
    )

Creates a YAML representation of the system's nodes and links, adding them to `yaml_data`.
If the availability node is connected to all other nodes, it is not included in the `techs` section,
otherwise, it is included in the `techs` section and the links are added to the `links` section.
"""
function add_techs_and_links!(
    yaml_data::OrderedDict,
    nodes::Vector{<:EMB.Node},
    links::Vector{<:Link},
    misc::Dict,
    inv_default_map::OrderedDict,
)
    # Create a YAML representation of the system's nodes and links
    techs = OrderedDict(
        node.id => _to_dict(node, misc; inv_default_map) for node ∈ nodes
    )

    # Only write availability node and links to YAML if the availability node is connected
    # to all other nodes
    av = getfirst(x -> isa(x, Availability), nodes)
    all_connected_to_av::Bool = true
    if isnothing(av)
        all_connected_to_av = false
    else
        for link ∈ links
            if !(link.to == av || link.from == av)
                all_connected_to_av = false
                break
            end
        end
    end
    if all_connected_to_av
        delete!(techs, av.id)
        yaml_data["techs"] = techs
    else
        yaml_data["techs"] = techs
        yaml_data["links"] = OrderedDict(
            link.id => _to_dict(link, misc; inv_default_map) for link ∈ links
        )
    end
end

"""
    find_first_key(map::Dict, fun::Function)

Finds the first key in `map` for which the value satisfies the condition defined by `fun`.
"""
function find_first_key(map::Dict, fun::Function)
    for (k, v) ∈ map
        if fun(v) && !isnothing(k) && !isempty(k)
            return k
        end
    end
end

"""
    add_fields_input_map!(
        yaml_data::OrderedDict,
        inv_element::Any,
        element::Any,
        misc::Dict,
        inv_default_map::OrderedDict,
    )

Adds fields to `yaml_data` for the given `element` using the provided `input_map` function.
The `input_map` function returns a dictionary of key-value pairs, where the keys are the
field names and the values are functions that extract the corresponding values from the `element`.

A field of an element is added to `yaml_data` if the value is not equal to the default value
of the field in the `inv_default_map`.

The `misc` dictionary is used to keep track of the nested field names in case the values are
written to .csv-files.
"""
function add_fields_input_map!(
    yaml_data::OrderedDict,
    inv_element::Any,
    element::Any,
    misc::Dict,
    inv_default_map::OrderedDict,
)
    for (key, fun) ∈ input_map(element)
        push!(misc[:nested_field], string(key))
        vals = extract_values(fun(element), misc)
        pop!(misc[:nested_field])

        # Only add entries for nodes anchored to a default entry if the values are different
        if !(
            inv_element ∈ keys(inv_default_map) &&
            haskey(inv_default_map[inv_element]["element_data"], key) &&
            vals == inv_default_map[inv_element]["element_data"][key]
        )
            yaml_data[key] = vals
        end
    end
end

"""
    add_anchor!(yaml_data::OrderedDict, element::Any, inv_default_map::OrderedDict)

Adds the anchor field to `yaml_data` for the given `element` (if available in `inv_default_map`).
"""
function add_anchor!(
    yaml_data::OrderedDict,
    element::Any,
    inv_default_map::OrderedDict,
)
    if element ∈ keys(inv_default_map)
        yaml_data[Symbol("<<")] = Symbol("*$(inv_default_map[element]["anchor"])")
    end
end

"""
    extract_values(dict::Dict, misc::Dict)
    extract_values(profile::TimeProfile, misc::Dict)
    extract_values(profile::StrategicProfile{T,FixedProfile{T}}, ::Dict) where {T}
    extract_values(profile::FixedProfile, ::Dict)
    extract_values(val::Any, ::Dict)

Converts the input into the values of the input files, depending on its type:

- A `Dict` is converted entry by entry.
- A `TimeProfile` is written as dictionary with the keys `type` and `values` (see
  [`profile_to_dict`](@ref)) if it has at most two nested levels (see
  [`profile_depth`](@ref)) and if none of its arrays is longer than
  `misc[:profile_threshold]` (see [`max_length`](@ref)). Otherwise, it is written to a CSV
  file through [`profile_to_csv`](@ref).
- A `StrategicProfile` of `FixedProfile`s is written as array, independent of its length.
- A `FixedProfile` is written as number.
- Other values are returned unchanged.
"""
function extract_values(dict::Dict, misc::Dict)
    # Extract values from the dictionary
    values = OrderedDict{String,Any}()
    for (key, value) ∈ dict
        push!(misc[:nested_field], string(key))
        values[string(key)] = extract_values(value, misc)
        pop!(misc[:nested_field])
    end
    return values
end
function extract_values(profile::TimeProfile, misc::Dict)
    if profile_depth(profile) > 2 || max_length(profile) > misc[:profile_threshold]
        return profile_to_csv(profile, misc)
    end
    return profile_to_dict(profile)
end
function extract_values(profile::StrategicProfile{T,FixedProfile{T}}, ::Dict) where {T}
    return [p.val for p ∈ profile.vals]
end
function extract_values(profile::FixedProfile, ::Dict)
    return profile.val
end
function extract_values(val::Any, ::Dict)
    return val
end

"""
    max_length(::FixedProfile)
    max_length(profile::Union{OperationalProfile,PartitionProfile})
    max_length(profile::Union{StrategicProfile,RepresentativeProfile,ScenarioProfile})
    max_length(profile::StrategicStochasticProfile)

Returns the length of the longest array of `profile` at any of its levels, *e.g.*, the
number of strategic periods, branches, representative periods, or scenarios, or the length
of an operational or partition profile. A `FixedProfile` has the length 1.
"""
max_length(::FixedProfile) = 1
max_length(profile::Union{OperationalProfile,PartitionProfile}) = length(profile.vals)
function max_length(profile::Union{StrategicProfile,RepresentativeProfile,ScenarioProfile})
    return max(length(profile.vals), maximum(max_length, profile.vals))
end
function max_length(profile::StrategicStochasticProfile)
    return max(
        length(profile.vals),
        maximum(length, profile.vals),
        maximum(max_length(p) for branches ∈ profile.vals for p ∈ branches),
    )
end

"""
    profile_depth(::FixedProfile)
    profile_depth(::Union{OperationalProfile,PartitionProfile})
    profile_depth(profile::Union{StrategicProfile,RepresentativeProfile,ScenarioProfile})
    profile_depth(profile::StrategicStochasticProfile)

Returns the number of nested profile levels of `profile`, *e.g.*, 2 for a `StrategicProfile`
of `OperationalProfile`s. A `FixedProfile` does not count as level.
"""
profile_depth(::FixedProfile) = 0
profile_depth(::Union{OperationalProfile,PartitionProfile}) = 1
function profile_depth(
    profile::Union{StrategicProfile,RepresentativeProfile,ScenarioProfile},
)
    return 1 + maximum(profile_depth, profile.vals)
end
function profile_depth(profile::StrategicStochasticProfile)
    return 1 + maximum(profile_depth(p) for branches ∈ profile.vals for p ∈ branches)
end

"""
    profile_to_dict(profile::FixedProfile)
    profile_to_dict(profile::T) where {T<:Union{OperationalProfile,PartitionProfile}}
    profile_to_dict(profile::T) where {T<:Union{StrategicProfile,RepresentativeProfile,ScenarioProfile}}
    profile_to_dict(profile::StrategicStochasticProfile)

Converts `profile` into the dictionary with the keys `type` and `values` read by
[`time_profile`](@ref). The entries of nested profiles are numbers for `FixedProfile`s and
dictionaries otherwise.
"""
profile_to_dict(profile::FixedProfile) = profile.val
function profile_to_dict(profile::T) where {T<:Union{OperationalProfile,PartitionProfile}}
    return OrderedDict("type" => _profile_type(T), "values" => profile.vals)
end
function profile_to_dict(
    profile::T,
) where {T<:Union{StrategicProfile,RepresentativeProfile,ScenarioProfile}}
    return OrderedDict(
        "type" => _profile_type(T),
        "values" => profile_to_dict.(profile.vals),
    )
end
function profile_to_dict(profile::StrategicStochasticProfile)
    return OrderedDict(
        "type" => "strategic_stochastic",
        "values" => [profile_to_dict.(branches) for branches ∈ profile.vals],
    )
end

"""
    profile_to_csv(profile::TimeProfile, filename::String, metadata::Vector{String})
    profile_to_csv(profile::TimeProfile, misc::Dict)

Converts a `TimeProfile` into a CSV file starting with `metadata` (being a `Vector` of
`String`s where each component represents a line in the CSV file and should start with `#`).

When `misc` is given, the file is written to the folder `misc[:time_series_folder]` with the
metadata `misc[:default_metadata]` and a file name joining the entries of
`misc[:nested_field]`. The method returns the path of the file, that is the value written to
the input file. It is used by [`extract_values`](@ref).
"""
function profile_to_csv(
    profile::TimeProfile,
    filename::String,
    metadata::Vector{String},
)
    # Create a DataFrame from the profile
    df = profile_to_df(profile)

    # Sort the columns in the desired order
    desired_order = ["sp", "branch", "rp", "scp", "part", "op", "val"]
    cols = intersect(desired_order, names(df))

    # Write the metadata and profile to a CSV file
    open(filename, "w") do io
        for line ∈ metadata
            println(io, line)
        end
        CSV.write(io, df[:, cols]; append=true, header=true)
    end
end
function profile_to_csv(profile::TimeProfile, misc::Dict)
    time_series_folder = misc[:time_series_folder]
    if !isdir(time_series_folder)
        mkpath(time_series_folder)
    end
    filename = join(misc[:nested_field], "_") * ".csv"
    misc[:output_file] = joinpath(time_series_folder, filename)
    @info "Writing $(misc[:output_file])"
    profile_to_csv(profile, misc[:output_file], misc[:default_metadata])
    return misc[:output_file]
end

"""
    profile_to_df(profile::TimeProfile)

Converts a `TimeProfile` into a `DataFrame`.
"""
function profile_to_df(profile::StrategicStochasticProfile)
    dfs::Vector{DataFrame} = []
    for (sp, subval) ∈ enumerate(profile.vals), (branch, val) ∈ enumerate(subval)
        df = profile_to_df(val)
        insertcols!(df, 1, :branch => branch)
        insertcols!(df, 1, :sp => sp)
        push!(dfs, df)
    end
    return coalesce.(vcat(dfs...; cols = :union), 1)
end
function profile_to_df(profile::StrategicProfile)
    dfs::Vector{DataFrame} = []
    for (sp, val) ∈ enumerate(profile.vals)
        df = profile_to_df(val)
        insertcols!(df, 1, :sp => sp)
        push!(dfs, df)
    end
    return coalesce.(vcat(dfs...; cols = :union), 1)
end
function profile_to_df(profile::RepresentativeProfile)
    dfs::Vector{DataFrame} = []
    for (rp, val) ∈ enumerate(profile.vals)
        df = profile_to_df(val)
        insertcols!(df, 1, :rp => rp)
        push!(dfs, df)
    end
    return coalesce.(vcat(dfs...; cols = :union), 1)
end
function profile_to_df(profile::ScenarioProfile)
    dfs::Vector{DataFrame} = []
    for (scp, val) ∈ enumerate(profile.vals)
        df = profile_to_df(val)
        insertcols!(df, 1, :scp => scp)
        push!(dfs, df)
    end
    return coalesce.(vcat(dfs...; cols = :union), 1)
end
function profile_to_df(profile::PartitionProfile)
    return DataFrame(part=1:length(profile.vals), val=profile.vals)
end

function profile_to_df(profile::OperationalProfile)
    return DataFrame(op=1:length(profile.vals), val=profile.vals)
end

function profile_to_df(profile::FixedProfile)
    return DataFrame(val=[profile.val])
end

"""
    includes_area(case::Case)

Check if the case includes elements from the EnergyModelsGeography package.
"""
function includes_area(case::Case)
    for elements ∈ reverse(get_elements_vec(case))
        for element ∈ elements
            if issubset((:lon, :lat, :node), propertynames(element))
                return true
            end
        end
    end
    return false
end

"""
    is_written(::Any)
    is_written(::EMB.Node)
    is_written(::Link)

Returns whether an element is written to the input files by [`create_input_files`](@ref).
[`create_input_files`](@ref) warns for elements that are not written, *e.g.*, elements of
new element descriptions.

The default method returns `false`, while `Node`s and `Link`s are written.
"""
is_written(::Any) = false
is_written(::EMB.Node) = true
is_written(::Link) = true

"""
    parse_case(case::Case)

Parse the case and return a `AbstractSystem` instance.
"""
function parse_case(case::Case)
    return includes_area(case) ? SystemGeo(case) : System(case)
end

"""
    add_anchor_to_yaml_string(yaml_string::String, default_map::OrderedDict)

Adds YAML anchors to the `yaml_string` for each key in `default_map`.
The anchor is added to the first top-level key that is equal to the id of the entry.
"""
function add_anchor_to_yaml_string(yaml_string::String, default_map::OrderedDict)
    for dict ∈ keys(default_map)
        id = dict["id"]
        yaml_string = replace(
            yaml_string,
            Regex("^\\Q$(id)\\E:", "m") => "$id: &$(dict["anchor"])";
            count=1,
        )
    end
    return yaml_string
end

"""
    unquote_merge_keys(yaml_string::String)

Turns the quoted merge keys and aliases written by `YAML` 0.4.18 and later
(`"<<": "*anchor"`) back into merge keys (`<<: *anchor`).
The unquoted form of earlier versions is left unchanged.
"""
function unquote_merge_keys(yaml_string::String)
    return replace(
        yaml_string,
        Regex("^(\\s*)\"?<<\"?: \"?\\*([^\"\\s]+)\"?\$", "m") => s"\1<<: *\2",
    )
end

"""
    getfirst(f::Function, a::Vector)

Return the first element of Vector `a` satisfying the requirement of Function `f`.
"""
function getfirst(f::Function, a::Vector)
    index = findfirst(f, a)
    return isnothing(index) ? nothing : a[index]
end
