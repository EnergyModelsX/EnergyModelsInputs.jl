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
create_case(modeltype::EnergyModel, casedata::CaseData)
```

## [Extension functions](@id lib-int-fun-ext)

The following functions are incoporated for adding all instances for a given type:

```@docs
create_modeltype(type::Type{OperationalModel}, folder::String, 𝒫::Vector{<:Resource}, 𝒯::TimeStructure, storyline::AbstractStoryline)
create_resources
create_nodes(case_data::AbstractCaseData, case_desc::AbstractCaseDesc, modeltype::EnergyModel)
create_links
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
match_node
save_results
```

#### [Merge utility functions](@id lib-int-util-merge)

```@docs
merge_case!
merge_inputs_storyline!
merge_yaml!
merge_yaml_deep!
```

#### [Storyline utility functions](@id lib-int-util-storyline)

```@docs
traverse_dict
update_dict
re_add_tags!
get_path
```
