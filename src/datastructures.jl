"""
    abstract type AbstractStoryline

Supertype for storylines which can be utilized for including generalized changes for a given
storyline.
"""
abstract type AbstractStoryline end

"""
    struct RefStoryline <: AbstractStoryline

The storylines are used to explore specific uncertain future pathways by changing
assumptions about, for instance, technology data, by reading different input data or using
multiple dispatch.

# Fields
- **`name::String`** Name of the storyline and of the subfolder containing specific
  storyline data.
"""
struct RefStoryline <: AbstractStoryline
    name::String
end

"""
    abstract type AbstractCaseDesc

Supertype for case descriptions. Case descriptions are internal functions that are utilized
for simplified extraction of data from the input file.
"""
abstract type AbstractCaseDesc end

"""
    struct CaseDesc <: AbstractCaseDesc

Description of the energy system in the case, i.e. list of technologies technologies used.

# Fields
- **`techs::Array`** Array of technologies present in the case study.
"""
struct CaseDesc <: AbstractCaseDesc
    techs::Dict{Any,Any}
    links::Dict{Any,Any}
end

"""
    EMB.get_nodes(case_desc::AbstractCaseDesc)

Returns the technologies of the case description.
"""
EMB.get_nodes(case_desc::AbstractCaseDesc) = case_desc.techs

"""
    EMB.get_links(case_desc::AbstractCaseDesc)

Returns the links of the case description.
"""
EMB.get_links(case_desc::AbstractCaseDesc) = case_desc.links


"""
    abstract type AbstractInputCase <:AbstractCase

Supertype for creating the input cases for creating a model instance.
"""
abstract type AbstractInputCase <:AbstractCase end

"""
    abstract type AbstractGeoInputCase <: AbstractInputCase

Supertype for creating the input cases for creating a model instance, when
`EnergyModelsGeography` should be considered.
"""
abstract type AbstractGeoInputCase <: AbstractInputCase end

"""
    struct BaseCase <: AbstractInputCase

Definition of a simple base case. Other case can be defined to run sensitivities while taking
advantage of multiple dispatch.

All fields **must** be provided without the `.yml` suffix.

# Fields
- **`global_data_file::String`** is the file name for the global data.
- **`resource_file::String`** is the file name for the resources.
- **`tech_file::String`** is the file name for the individual nodes. The file can be empty.
- **`case_name::String`** is the file name for the complete case description.

!!! tip "Naming convention"
    You can create the type by only providing the argument `case_name`. In this case, the
    files must have the following names:

    - `global_data_file = global_data.yml`
    - `resource_file = resources.yml`
    - `tech_file = techs.yml`
"""
struct BaseCase <: AbstractInputCase
    global_data_file::String
    resource_file::String
    tech_file::String
    case_name::String
end
function BaseCase(case_name::String)
    return BaseCase("global_data", "resources", "techs", case_name)
end

"""
    struct GeoBaseCase <: AbstractInputCase

Definition of the case used with geography. Other cases can be defined to run sensitivities
while taking advantage of multiple dispatch.

All fields **must** be provided without the `.yml` suffix.

# Fields
- **`global_data_file::String`** is the file name for the global data.
- **`resource_file::String`** is the file name for the resources.
- **`tech_file::String`** is the file name for the individual nodes. The file can be empty.
- **`region_file::String`** is the file name for the individual regions. The file can be empty.
- **`mode_file::String`** is the file name for the individual transmission modes. The file
  can be empty.
- **`case_name::String`** is the file name for the complete case description.

!!! tip "Naming convention"
    You can create the type by only providing the argument `case_name`. In this case, the
    files must have the following names:

    - `global_data_file = global_data.yml`
    - `resource_file = resources.yml`
    - `tech_file = techs.yml`
    - `region_file = regions.yml`
    - `mode_file = transmission_modes.yml`
"""
struct GeoBaseCase <: AbstractGeoInputCase
    global_data_file::String
    resource_file::String
    tech_file::String
    region_file::String
    mode_file::String
    case_name::String
end

function GeoBaseCase(case_name::String)
    return GeoBaseCase(
        "global_data",
        "resources",
        "techs",
        "regions",
        "transmission_modes",
        case_name,
    )
end

"""
    file_names(case::BaseCase)
    file_names(case::GeoBaseCase)

Returns an Array of the file names in the correct order for the copying operation.

The default order is given by the file names in the fields 1) `global_data`, 2) `resource_file`,
3) `tech_file`, and 4) `case_name` while a [`GeoBaseCase`](@ref) changes this to
1) `global_data`, 2) `resource_file`, 3) `tech_file`, 4) `region_file`, 5) `mode_file`, and
4) `case_name`
"""
file_names(case::BaseCase) =
    [case.global_data_file, case.resource_file, case.tech_file, case.case_name]
file_names(case::GeoBaseCase) =
    [
        case.global_data_file, case.resource_file, case.tech_file,
        case.region_file, case.mode_file, case.case_name
]

"""
    merge_names(case::AbstractInputCase)

Returns an Array of the file names in the correct order for the merging operation.

The default approach uses the values provided by [`file_names`](@ref) from the third entry.
"""
merge_names(case::AbstractInputCase) = file_names(case)[3:end]

"""
    abstract type AbstractExtraCaseData

Supertype for additional case data.
"""
abstract type AbstractExtraCaseData end

"""
    abstract type AbstractCaseData

Supertype for the internal case data.
"""
abstract type AbstractCaseData end

"""
    struct CaseData{T<:AbstractCaseDesc} <: AbstractCaseData

Defines all the necessary data for running the case.

# Fields
- **`case::AbstractInputCase`** is the used case.
- **`storyline::AbstractStoryline`** is the used `Storyline`.
- **`case_desc::T`** is the description of the case, incl. technologies.
- **`time_structure::TimeStructure`** is the used `Timestructure`.
- **`modeltype::EnergyModel`** is the model type use in the analysis.
- **`extra_case_data::Dict{String,AbstractExtraCaseData}`** can be used to define extra case
  data needed in other packages.
"""
struct CaseData{T<:AbstractCaseDesc} <: AbstractCaseData
    case::AbstractInputCase
    storyline::AbstractStoryline
    case_desc::T
    time_structure::TimeStructure
    products::Array{Resource}
    modeltype::EnergyModel
    extra_case_data::Vector{AbstractExtraCaseData}
end

"""
    case(casedata::AbstractCaseData)

Returns the case of the case data.
"""
case(casedata::AbstractCaseData) = casedata.case

"""
    storyline(casedata::AbstractCaseData)

Returns the storyline of the case data.
"""
storyline(casedata::AbstractCaseData) = casedata.storyline

"""
    case_desc(casedata::AbstractCaseData)

Returns the case description of the case data.
"""
case_desc(casedata::AbstractCaseData) = casedata.case_desc

"""
    EMB.get_nodes(casedata::AbstractCaseData)

Returns the technologies of the case case description of the case data.
"""
EMB.get_nodes(casedata::AbstractCaseData) = get_nodes(case_desc(casedata))

"""
    EMB.get_links(casedata::AbstractCaseData)

Returns the links of the case case description of the case data.
"""
EMB.get_links(casedata::AbstractCaseData) = get_links(case_desc(casedata))

"""
    EMB.get_time_struct(casedata::AbstractCaseData)

Returns the global data of the case data.
"""
EMB.get_time_struct(casedata::AbstractCaseData) = casedata.time_structure

"""
    EMB.get_products(casedata::AbstractCaseData)

Returns the productes of the case data.
"""
EMB.get_products(casedata::AbstractCaseData) = casedata.products

"""
    get_modeltype(casedata::AbstractCaseData)

Returns the modeltype of the case data.
"""
get_modeltype(casedata::AbstractCaseData) = casedata.modeltype

"""
    name(sl::AbstractStoryline)
    name(case::AbstractInputCase)

Returns the name of the storyline or input case.
"""
name(sl::AbstractStoryline) = sl.name
name(case::AbstractInputCase) = case.case_name
