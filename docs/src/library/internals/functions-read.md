# [Internal functions - Reading](@id lib-int-fun-read)

## [Index](@id lib-int-fun-read-idx)

```@index
Pages = ["functions-read.md"]
```

```@meta
CurrentModule = EnergyModelsInputs
```

## [Core functions](@id lib-int-fun-read-core)

```@docs
create_casedata
create_casedesc(data::Dict, casetype::AbstractInputCase, storyline::AbstractStoryline)
create_case(casedata::AbstractCaseData, modeltype::EnergyModel)
```

The functions for creating the individual element descriptions and their elements are described on the page *[Internal functions - Element descriptions](@ref lib-int-fun-elem_desc)*.

## [Extension functions](@id lib-int-fun-read-ext)

The following functions are incorporated for adding all instances for a given type:

```@docs
create_modeltype(type::Type{OperationalModel}, dir_data::String, data::Dict, 𝒫::Vector{<:Resource}, 𝒯::TimeStructure, storyline::AbstractStoryline)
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

## [Utility functions](@id lib-int-fun-read-util)

```@docs
cp_input!
_warn_type
match_node
map_type
save_results
```

## [Merge functions](@id lib-int-fun-read-merge)

```@docs
merge_case
merge_yaml
```

## [Storyline functions](@id lib-int-fun-read-storyline)

```@docs
traverse_dict
update_dict
re_add_tags
get_path
```
