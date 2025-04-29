
""" An abstract storyline type
"""
abstract type AbstractStoryline end
""" An abstract case data type
"""
abstract type AbstractCaseData end
""" An abstract case description type
"""
abstract type AbstractCaseDesc end
""" An abstract case type
"""
abstract type AbstractCase end
""" An abstract geo case type
"""
abstract type AbstractGeoCase <: AbstractCase end
""" An abstract type for additional case data
"""
abstract type AbstractExtraCaseData end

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
    name(sl::AbstractStoryline)

Returns the name of the storyline.
"""
name(sl::AbstractStoryline) = sl.name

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
    struct BaseCase <: AbstractCase

Definition of the case used. Other case can be defined to run sensitivities while taking
advantage of multiple dispatch.
"""
struct BaseCase <: AbstractCase end

"""
    struct GeoBaseCase <: AbstractCase

Definition of the case used with geography. Other cases can be defined to run sensitivities
while taking advantage of multiple dispatch.
"""
struct GeoBaseCase <: AbstractGeoCase end

"""
    struct EmptyExtraCaseData <: AbstractExtraCaseData

Empty extra case data.
"""
struct EmptyExtraCaseData <: AbstractExtraCaseData end

"""
    struct CaseData <: AbstractCaseData

Defines all the necessary data for running the case.

# Fields
- **`case::AbstractCase`** is the used case.
- **`storyline::AbstractStoryline`** is the used `Storyline`.
- **`case_desc::GeoCaseDesc`** is the description of the case, incl. technologies.
- **`time_structure::TimeStructure`** is the used `Timestructure`.
- **`modeltype::EnergyModel`** is the model type use in the analysis.
- **`extra_case_data::Dict{String,AbstractExtraCaseData}`** can be used to define extra case
  data needed in other packages.
"""
struct CaseData <: AbstractCaseData
    case::AbstractCase
    storyline::AbstractStoryline
    case_desc::AbstractCaseDesc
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
