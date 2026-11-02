"""
    abstract type AbstractStoryline

Supertype for storylines which can be utilized for including generalized changes for a given
storyline.
"""
abstract type AbstractStoryline end

"""
    struct BaseStoryline <: AbstractStoryline

The base storyline is the default `Storyline`. It utilizes the data within the main folder.

# Fields
- **`name_base::String`** is the name of the main folder, and hence, the base storyline used
  in all subsequent analyses. If not provided, it utilizes the value of `Default`.
"""
struct BaseStoryline <: AbstractStoryline
    name_base::String
end
BaseStoryline() = BaseStoryline("Default")

"""
    struct Storyline <: AbstractStoryline

The storylines are used to explore specific uncertain future pathways by changing
assumptions about, for instance, technology data, by reading different input data or using
multiple dispatch.

!!! note "Renaming"
    We renamed `RefStoryline` to `Storyline` as it is more precise regarding what the type
    should be used for. We kept a constructor for `RefStoryline` to simplify the transition.

# Fields
- **`name::String`** is the name of the storyline and of the subfolder containing specific
  storyline data.
- **`name_base::String`** is the name of the main folder, and hence, the base storyline used
  in all subsequent analyses. If not provided, it utilizes the value of `Default`.
"""
struct Storyline <: AbstractStoryline
    name::String
    name_base::String
end
Storyline(name::String) = Storyline(name, "Default")
RefStoryline(name::String) = Storyline(name)

"""
    abstract type AbstractCaseDesc

Supertype for case descriptions. Case descriptions are internal types that are utilized
for simplified extraction of data from the input file.
"""
abstract type AbstractCaseDesc end

"""
    struct CaseDesc <: AbstractCaseDesc

Description of the energy system in the case, i.e. list of technologies used.

# Fields
- **`techs::Dict{Any,Any}`** is the dictionary of technologies present in the case study.
- **`links::Dict{Any,Any}`** is the dictionary of links present in the case study.
"""
struct CaseDesc <: AbstractCaseDesc
    techs::Dict{Any,Any}
    links::Dict{Any,Any}
end

"""
    struct FVCaseDesc <: AbstractCaseDesc

Description of the energy system in the case, *i.e.*, the list of technologies, their links,
and potential future values.

# Fields
- **`techs::Dict{Any,Any}`** is the dictionary of technologies present in the case study.
- **`links::Dict{Any,Any}`** is the dictionary of links present in the case study.
- **`fut_val::Dict{Any, Any}`** is the dictionary of future value types present in the case
  study.
"""
struct FVCaseDesc <: AbstractCaseDesc
    techs::Dict{Any,Any}
    links::Dict{Any,Any}
    fut_val::Dict{Any,Any}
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
    abstract type AbstractInputCase <: AbstractCase

Supertype for creating the input cases for creating a model instance.
"""
abstract type AbstractInputCase <: AbstractCase end

"""
    abstract type AbstractGeoInputCase <: AbstractInputCase

Supertype for creating the input cases for creating a model instance, when
`EnergyModelsGeography` should be considered.
"""
abstract type AbstractGeoInputCase <: AbstractInputCase end

"""
    struct BaseCase <: AbstractInputCase

Definition of a simple base case. Other cases can be defined to run sensitivities while taking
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

The order is given by the file names in the fields
* [`BaseCase`](@ref): 1) `global_data_file`, 2) `resource_file`, 3) `tech_file`, and 4)
  `case_name`.
* [`GeoBaseCase`](@ref): 1) `global_data_file`, 2) `resource_file`, 3) `tech_file`, 4)
  `region_file`, 5) `mode_file`, and 6) `case_name`.
"""
file_names(case::BaseCase) =
    [case.global_data_file, case.resource_file, case.tech_file, case.case_name]
file_names(case::GeoBaseCase) =
    [
        case.global_data_file, case.resource_file, case.tech_file,
        case.region_file, case.mode_file, case.case_name,
    ]

"""
    element_names(case::BaseCase)
    element_names(case::GeoBaseCase)

Returns an Array of the elements names in the correct order for the merging operation.

The order is given by
* [`BaseCase`](@ref): "techs", "links", and "future_values".
* [`GeoBaseCase`](@ref): "areas", "transmissions", and "future_values".
"""
element_names(case::BaseCase) = ["techs", "links", "future_values"]
element_names(case::GeoBaseCase) = ["areas", "transmissions", "future_values"]

"""
    merge_names(case::AbstractInputCase)

Returns an Array of the file names in the correct order for the merging operation.

The default approach uses the values provided by [`file_names`](@ref) from the third entry
up to the second last. This implies it omits the `global_data_file`, the `resource_file`,
and the `case_name` file.
"""
merge_names(case::AbstractInputCase) = file_names(case)[3:(end-1)]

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
- **`data_path::String`** is the absolute path to the main folder for the input data.
- **`case::AbstractInputCase`** is the used case.
- **`storyline::AbstractStoryline`** is the used `Storyline`.
- **`case_desc::T`** is the description of the case, incl. technologies.
- **`time_structure::TimeStructure`** is the used `TimeStructure`.
- **`products::Array{Resource}`** are the resources used in the analysis.
- **`modeltype::EnergyModel`** is the model type used in the analysis.
- **`extra_case_data::Vector{AbstractExtraCaseData}`** can be used to define extra case
  data needed in other packages.
"""
struct CaseData{T<:AbstractCaseDesc} <: AbstractCaseData
    data_path::String
    case::AbstractInputCase
    storyline::AbstractStoryline
    case_desc::T
    time_structure::TimeStructure
    products::Array{Resource}
    modeltype::EnergyModel
    extra_case_data::Vector{AbstractExtraCaseData}
end

"""
    data_path(casedata::AbstractCaseData)

Returns the data path of the case data.
"""
data_path(casedata::AbstractCaseData) = casedata.data_path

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

Returns the technologies of the case description of the case data.
"""
EMB.get_nodes(casedata::AbstractCaseData) = get_nodes(case_desc(casedata))

"""
    EMB.get_links(casedata::AbstractCaseData)

Returns the links of the case description of the case data.
"""
EMB.get_links(casedata::AbstractCaseData) = get_links(case_desc(casedata))

"""
    EMB.get_time_struct(casedata::AbstractCaseData)

Returns the time structure of the case data.
"""
EMB.get_time_struct(casedata::AbstractCaseData) = casedata.time_structure

"""
    EMB.get_products(casedata::AbstractCaseData)

Returns the products of the case data.
"""
EMB.get_products(casedata::AbstractCaseData) = casedata.products

"""
    get_modeltype(casedata::AbstractCaseData)

Returns the modeltype of the case data.
"""
get_modeltype(casedata::AbstractCaseData) = casedata.modeltype

"""
    name(sl::AbstractStoryline)
    name(sl::BaseStoryline)
    name(case::AbstractInputCase)

Returns the name of the storyline or input case.
"""
name(sl::AbstractStoryline) = sl.name
name(sl::BaseStoryline) = sl.name_base
name(case::AbstractInputCase) = case.case_name

"""
    name_base(sl::AbstractStoryline)

Returns the base name for the storyline.
"""
name_base(sl::AbstractStoryline) = sl.name_base

"""
    AbstractSystem

Supertype for objects representing a sub system of a `Case`.
"""
abstract type AbstractSystem <: AbstractCase end

"""
    System

Type for storing processed system data from EnergyModelsBase.

# Fields
- **`T::TimeStructure`** is the time structure of the model.
- **`products::Vector{<:Resource}`** are the resources that should be incorporated into the
  model.
- **`elements::Vector{Vector}`** are the vectors of `AbstractElement`
  that should be included in the analysis.
"""
struct System <: AbstractSystem
    T::TimeStructure
    products::Vector{<:Resource}
    elements::Vector{Vector}
end
function System(case::Case)
    return System(
        get_time_struct(case),
        get_products(case),
        get_elements_vec(case),
    )
end

"""
    SystemGeo

Type for storing processed system data from EnergyModelsGeography.

# Fields
- **`T::TimeStructure`** is the time structure of the model.
- **`products::Vector{<:Resource}`** are the resources that should be incorporated into the
  model.
- **`elements::Vector{Vector}`** are the vectors of `AbstractElement`
  that should be included in the analysis.
"""
struct SystemGeo <: AbstractSystem
    T::TimeStructure
    products::Vector{<:Resource}
    elements::Vector{Vector}
end
function SystemGeo(case::Case)
    return SystemGeo(
        get_time_struct(case),
        get_products(case),
        get_elements_vec(case),
    )
end

Base.show(io::IO, system::AbstractSystem) = dump(io, system; maxdepth=1)

"""
    EMB.get_time_struct(system::AbstractSystem)

Returns the time structure of the AbstractSystem `system`.
"""
EMB.get_time_struct(system::AbstractSystem) = system.T

"""
    EMB.get_products(system::AbstractSystem)

Returns the vector of products of the AbstractSystem `system`.
"""
EMB.get_products(system::AbstractSystem) = system.products

"""
    EMB.get_elements_vec(system::AbstractSystem)

Returns the vector of element-vectors of the AbstractSystem `system`.
"""
EMB.get_elements_vec(system::AbstractSystem) = system.elements

"""
    EMB.get_links(system::AbstractSystem)

Returns the vector of `Link`s of the `AbstractSystem` `system`.
"""
EMB.get_links(system::AbstractSystem) =
    filter(el -> isa(el, Vector{<:Link}), EMB.get_elements_vec(system))[1]

"""
    EMB.get_nodes(system::AbstractSystem)

Returns the vector of `Node`s of the `AbstractSystem` `system`.
"""
EMB.get_nodes(system::AbstractSystem) =
    filter(el -> isa(el, Vector{<:EMB.Node}), EMB.get_elements_vec(system))[1]

"""
    abstract type AbstractConfig

Abstract supertype for different configuration options when using storylines.
"""
abstract type AbstractConfig end

"""
    struct DeepConfig <: AbstractConfig

Concrete type for deep merging.
"""
struct DeepConfig <: AbstractConfig end

"""
    struct NormalConfig <: AbstractConfig

Concrete type for normal merging.
"""
struct NormalConfig <: AbstractConfig end

"""
    StoryConfig(config::String)

Translate the string `config` into a corresponding [`AbstractConfig`](@ref) type.
A value of `deep` returns a [`DeepConfig`](@ref) while a value of `normal` returns a
[`NormalConfig`](@ref). Other values throw an `ArgumentError`.
"""
function StoryConfig(config::String)
    if config == "deep"
        return DeepConfig()
    elseif config == "normal"
        return NormalConfig()
    end
    throw(
        ArgumentError(
            "The storyline configuration `$(config)` is not supported. Please use " *
            "`normal` or `deep` in the file `storyline_config.yml`.",
        ),
    )
end
