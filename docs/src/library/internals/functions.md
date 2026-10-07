# [Functions - Internal](@id lib-int-fun)

## [Index](@id lib-int-fun-idx)

```@index
Pages = ["functions.md"]
```

```@meta
CurrentModule = EnergyModelsInputs
```

## [Core functions](@id lib-int-fun-core)

```@docs
create_casedata
create_casedesc(data::Dict, casetype::AbstractInputCase, storyline::AbstractStoryline)
create_case(casedata::CaseData{ElementCaseDesc}, modeltype::EnergyModel)
create_case(casedata::CaseData{<:Union{CaseDesc,FVCaseDesc}}, modeltype::EnergyModel)
```

## [Element description functions](@id lib-int-fun-elem_desc)

The following functions must or can be extended when introducing a new [`AbstractElementDesc`](@ref):

```@docs
create_element_desc(desc_type::Type{NodeLinkDesc}, data::Dict, casetype::AbstractInputCase, storyline::AbstractStoryline)
create_elements(desc::NodeLinkDesc, 𝒳ᵛᵉᶜ::Vector{Vector}, casedata::AbstractCaseData, modeltype::EnergyModel)
requires(::Type{<:AbstractElementDesc})
is_valid(::Type{<:AbstractElementDesc}, ::AbstractInputCase)
element_order(::Type{<:AbstractElementDesc})
get_element_desc
```

## [Extension functions](@id lib-int-fun-ext)

The following functions are incorporated for adding all instances for a given type:

```@docs
create_modeltype(type::Type{OperationalModel}, dir_data::String, dir_dest::String, 𝒫::Vector{<:Resource}, 𝒯::TimeStructure, storyline::AbstractStoryline)
create_resources
create_nodes(prefix::String, case_data::AbstractCaseData, case_desc::Union{AbstractCaseDesc,AbstractElementDesc}, modeltype::EnergyModel)
create_links
create_node_links
create_availability_links
```

For each individual type, you can provide new methods for the following functions:

```@docs
create_single_resource
create_single_data(data_type::Type{<:EmissionsData}, element_type, node_data::Dict, case_data::AbstractCaseData, modeltype::EnergyModel,)
create_emission_data
create_single_node
create_single_link
```

### [Utility functions](@id lib-int-util)

#### [General utility functions](@id lib-int-util-gen)

```@docs
cp_input!
match_node
map_type
save_results
```

#### [Merge utility functions](@id lib-int-util-merge)

```@docs
merge_case!
merge_yaml!
```

#### [Storyline utility functions](@id lib-int-util-storyline)

```@docs
traverse_dict
update_dict
re_add_tags!
get_path
```

### [Write functions](@id lib-int-write)

#### [Write files functions](@id lib-int-write-files)

The following files are utilized to write the corresponding `EnergyModelsInputs` files.

```@docs
create_global_data_file(model::EnergyModel, folder_default::String, misc::Dict)
create_resources_file
create_techs_file
create_case_file
create_storyline_file
```

#### [Write extension functions](@id lib-int-write-ext)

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
add_data!
includes_area
getfirst
parse_case
add_techs_and_links!
find_first_key
```

#### [Write utility functions](@id lib-int-write-util)

```@docs
add_empty_lines
_to_dict
add_fields_input_map!
add_anchor!
```

#### [Write `TimeProfile` functions](@id lib-int-write-prof)

The following functions are used to create the time profile CSV files.

```@docs
extract_values
max_length
profile_to_csv
profile_to_df
```
