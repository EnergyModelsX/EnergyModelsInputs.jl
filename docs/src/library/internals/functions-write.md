# [Internal functions - Writing](@id lib-int-fun-write)

## [Index](@id lib-int-fun-write-idx)

```@index
Pages = ["functions-write.md"]
```

```@meta
CurrentModule = EnergyModelsInputs
```

## [Write files functions](@id lib-int-fun-write-files)

The following files are utilized to write the corresponding `EnergyModelsInputs` files.

```@docs
create_global_data_file(model::EnergyModel, folder_default::String, misc::Dict)
create_resources_file
create_techs_file
create_case_file
create_storyline_file
```

## [Write extension functions](@id lib-int-fun-write-ext)

The following functions are utilized for creating the individual technology descriptions.

For a generic element, the `input_map`-function is used to map an `EMX`-object to the input file format.

```@docs
input_map(node::EMB.Node)
input_map(link::Link)
input_map(data::EmissionsData)
```

For [`Data`](@extref EnergyModelsBase lib-pub-mod_data-data) types, the following function is included.

```@docs
process_emissions_dict
```

For [`Node`](@extref EnergyModelsBase lib-pub-nodes), the following functions are included:

```@docs
input_dict
output_dict
add_additional_fields!(map::OrderedDict{String,Any}, ::Any)
add_additional_fields!(map::OrderedDict{String,Any}, ::Direct)
add_capacity_field!
add_opex_fields!
```

Note, that `add_additional_fields!(map::OrderedDict{String,Any}, ::Any)` also works as a backup solution for any type.

Other internal functions include

```@docs
add_anchor_to_yaml_string
unquote_merge_keys
add_data!
includes_area
is_written(::Any)
getfirst
parse_case
add_techs_and_links!
find_first_key
```

## [Write utility functions](@id lib-int-fun-write-util)

```@docs
add_empty_lines
_to_dict
add_fields_input_map!
add_anchor!
```

## [Write `TimeProfile` functions](@id lib-int-fun-write-prof)

The following functions are used to write the time profiles to the input files or to CSV files.

```@docs
extract_values
max_length
profile_depth
profile_to_dict
profile_to_csv
profile_to_df
```
