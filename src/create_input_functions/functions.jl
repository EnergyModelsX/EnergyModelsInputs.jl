"""
    create_input_files(
        case::Case,
        modeltype::EnergyModel,
        folder::String;
        casename::String = "case_base",
        profile_threshold::Int64 = 10,
        default_map::OrderedDict = OrderedDict(),
        default_metadata::Vector{String} = [
            "#metadata: data name and description",
            "#metadata: ref to data source with timestamp",
            "#metadata: processing of the data from the source",
            "#metadata: Unit",
        ],
    )

Creates input files for the given `case` and `modeltype` in the specified `folder`.

## Arguments
- `case::Case` - The case type represents the chosen time structure, the included
  [`Resource`](@extref EnergyModelsBase.Resource)s, the different
  [`AbstractElement`](@extref EnergyModelsBase.AbstractElement)s 𝒳, and the potential
  coupling between the elements 𝒳.
  It is explained in more detail in its *[docstring](@extref EnergyModelsBase.Case)*. The
  argument can also be a `Dict` with the keys `:T`, `:products`, `:nodes`, `:links` and the
  additional fields`:areas` and `:transmission` if `EnergyModelsGeography` is used.
- `modeltype` - Used modeltype, that is a subtype of the type `EnergyModel`.
- `folder::String` - The folder where the input files should be created.
  If the folder does not exist, it will be created.

## Keyword arguments
- `casename::String = "case_base"` - The name of the case file to be created.
- `profile_threshold::Int64 = 10` - The threshold for creating CSV files for
  TimeProfiles. If the length of a TimeProfile exceeds this threshold, it will be written to
  a CSV file. This is the maximum length of the given time profile, that is an

  ```julia
  StrategicProfile([OperationalProfile(ones(10)), OperationalProfile(zeros(10))])
  ```

  has a length of 10. This approach is only working for a combination of `StrategicProfile`
  with either `FixedProfile` or `OperationalProfile`. All other profiles, including a plain
  `OperationalProfile`, are always written to a CSV file.
- `default_map::OrderedDict = OrderedDict()` - A map of default values with anchors to be
  used in the case file. The keys are dictionaries with the keys `"id"`, `"anchor"`, and
  `"element"`. The values are lists of elements that should use the default values.

  For example:
  If you have two elements `element1` and `element2` that should extract default values
  from an element `default_element`, you can create a default map like this:

  ```julia
  default_map = OrderedDict(
      Dict(
          "element" => default_element,
          "anchor" => "default_element_anchor",
          "id" => "default_element_id",
      ) => [element1, element2],
  ),
  ```

  The string `"default_element_id"` represents here the key of the default element in the
  yml-file and `"default_element_anchor"` is the anchor used in the case file.

- `default_metadata::Vector{String}` - The default set of meta data to populate the first
  lines of `.csv`-files.
"""
function create_input_files(
    case::Case,
    modeltype::EnergyModel,
    folder::String;
    casename::String         = "case_base",
    profile_threshold::Int64 = 10,
    default_map::OrderedDict = OrderedDict(),
    default_metadata::Vector{String} = [
        "#metadata: data name and description",
        "#metadata: ref to data source with timestamp",
        "#metadata: processing of the data from the source",
        "#metadata: Unit",
    ],
)
    # Warn for elements that are not written
    el_types = unique(
        nameof(typeof(el)) for 𝒳 ∈ get_elements_vec(case) for el ∈ 𝒳 if !is_written(el)
    )
    !isempty(el_types) && @warn(
        "The case includes elements of the type(s) `$(join(el_types, "`, `"))`, which " *
        "are not written to the input files.",
    )

    # Create the output folder if it does not exist
    folder_default = joinpath(folder, "Default")
    if !isdir(folder_default)
        mkpath(folder_default)
    end
    misc = Dict(
        :T => get_time_struct(case),
        :profile_threshold => profile_threshold,
        :nested_field => [],
        :time_series_folder => joinpath(folder_default, "time_series"),
        :output_file => "",
        :case => case,
        :default_map => default_map,
        :default_metadata => default_metadata,
    )

    # Create the global_data.yml file
    create_global_data_file(modeltype, folder_default, misc)

    # Create the resources.yml file
    create_resources_file(case, folder_default, misc)

    ## Create the techs.yml file
    inv_default_map = create_techs_file(folder_default, misc)

    # Create the case file (for a case using EnergyModelsGeography,
    # regions.yml and transmission_modes.yml are created as well in EMGExt.jl)
    create_case_file(parse_case(case), folder_default, casename, misc, inv_default_map)

    # Create the storyline file
    create_storyline_file(folder_default)
end
function create_input_files(case::Dict, modeltype::EnergyModel, folder::String; kwargs...)
    elements = [case[:nodes], case[:links]]
    if haskey(case, :areas)
        push!(elements, case[:areas])
    end
    if haskey(case, :transmission)
        push!(elements, case[:transmission])
    end
    case_new = Case(case[:T], case[:products], elements)
    create_input_files(case_new, modeltype, folder; kwargs...)
end

"""
    create_global_data_file(modeltype::EnergyModel, folder_default::String, misc::Dict)

Creates a global data file, `global_data.yml`, for the given `modeltype` in the specified `folder_default`.
The `misc` dictionary contains additional information for creating csv-files if needed.
"""
function create_global_data_file(modeltype::EnergyModel, folder_default::String, misc::Dict)
    filename = joinpath(folder_default, "global_data.yml")
    model_dict = OrderedDict(
        "emission_limit" => extract_values(emission_limit(modeltype), misc),
        "emission_price" => extract_values(emission_price(modeltype), misc),
        "co2_instance" => co2_instance(modeltype),
    )
    @info "Writing $filename"
    YAML.write_file(filename, model_dict)
end

"""
    create_resources_file(case::Case, folder_default::String, misc::Dict)

Creates a resources file, `resources.yml`, for the given `case` in the specified `folder_default`.
"""
function create_resources_file(case::Case, folder_default::String, misc::Dict)
    filename = joinpath(folder_default, "resources.yml")
    resources = OrderedDict(
        p.id => _to_dict(p, misc) for p ∈ get_products(case)
    )
    @info "Writing $filename"
    YAML.write_file(filename, resources)
end

"""
    create_techs_file(folder_default::String, misc::Dict)

Creates a techs file, `techs.yml`, at `folder_default` based on the misc[:default_map].

This file creates default values with anchors to be used in the case file.
"""
function create_techs_file(folder_default::String, misc::Dict)
    filename = joinpath(folder_default, "techs.yml")
    default_map = misc[:default_map]
    default_entries = keys(default_map)
    techs = OrderedDict()
    inv_default_map = OrderedDict{Any,OrderedDict}()
    for dict ∈ default_entries
        element_data = _to_dict(dict["element"], misc)
        if isa(dict["element"], Union{EMB.Node,EMB.Link})
            techs[dict["id"]] = element_data
        end
        for element ∈ default_map[dict]
            inv_default_map[element] =
                Dict(
                    "element_data" => element_data,
                    "anchor" => dict["anchor"],
                    "id" => dict["id"],
                )
        end
    end

    # Create a yaml_string to be formatted
    yaml_string = YAML.write(techs)

    # Remove empty strings and dictionaries
    yaml_string = replace(yaml_string, Regex("\"\"") => "")
    yaml_string = replace(yaml_string, Regex("{}") => "")

    # Add YAML anchors to be used in the case_base.yml file
    yaml_string = add_anchor_to_yaml_string(yaml_string, default_map)

    @info "Writing $filename"
    open(filename, "w") do io
        write(io, add_empty_lines(yaml_string; level_threshold=0))
    end
    return inv_default_map
end

"""
    create_case_file(
        case_system::AbstractSystem,
        folder::String,
        casename::String,
        misc::Dict,
        inv_default_map::OrderedDict,
    )

Creates a case file, `casename.yml`, for the given `case` in the specified `folder`.
The `misc` dictionary contains additional information for creating csv-files if needed.

The `inv_default_map` is used to check if the element is a default entry.
"""
function create_case_file(
    case_system::AbstractSystem,
    folder::String,
    casename::String,
    misc::Dict,
    inv_default_map::OrderedDict,
)
    filename = joinpath(folder, casename * ".yml")
    case_base = _to_dict(case_system, misc; inv_default_map)

    yaml_string = unquote_merge_keys(YAML.write(case_base))
    @info "Writing $filename"
    open(filename, "w") do io
        write(io, add_empty_lines(yaml_string; level_threshold=1))
    end
end

"""
    create_storyline_file(folder::String)

Creates a storyline file, `storyline_config.yml`, in the specified `folder`.
"""
function create_storyline_file(folder::String)
    filename = joinpath(folder, "storyline_config.yml")
    storyline_dict = OrderedDict(
        "global_data" => :normal,
        "resources" => :normal,
        "techs" => :normal,
        "transmission_modes" => :normal,
        "regions" => :deep,
        "case" => :deep,
    )
    @info "Writing $filename"
    YAML.write_file(filename, storyline_dict)
end
