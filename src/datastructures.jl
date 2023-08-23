
""" An abstract stroyline type
"""
abstract type StorylineType end
""" An abstract case data type
"""
abstract type CaseDataType end
""" An abstract case description type
"""
abstract type CaseDescType end 
""" An abstract case type
"""
abstract type CaseType end
""" An abstract type for additional case data
"""
abstract type ExtraCaseDataType end

""" Base storyline

The storylines are used to explore specific uncertain future pathways by changing assumptions about,
for instance, technology data, by reading different input data or using multiple dispatch.

# Fields 
**`Name::String`** Name of the storyline and of the subfolder containing specific storyline data.
"""
struct Storyline <: StorylineType
    Name::String
end

struct Storyline1 <: StorylineType
    Name::String
end

struct Storyline2 <: StorylineType
    Name::String
end

struct Storyline3 <: StorylineType
    Name::String
end

struct Storyline4 <: StorylineType
    Name::String
end

""" Case Description

Description of the energy system in the case, i.e. list of technologies technologies used.

# Fields 
**`Techs::Array`** Array of technologies present in the case study.
"""
struct CaseDesc <: CaseDescType
    Techs::Array
end

""" Base Case

Definition of the case used. Other case can be defined to run sensitivities while taking advantage of multiple dispatch.
"""
struct BaseCase <: CaseType end 

""" EmptyExtraCaseData

Empty extra case data.
"""
struct EmptyExtraCaseData <: ExtraCaseDataType end

""" Case Data

Defines all the necessary data for running the case.

# Fields 
**`Case::CaseType`** Case to be used.
**`Storyline::StorylineType`** Storyline to be used.
**`Case_desc::CaseDescType`** Description of the case, incl. technologies and if necessary areas.
**`T::TimeStructure`** Timestructrue to be used.
**`Extra_case_data::Dict{String,ExtraCaseDataType}`** Can be used to define extra case data needed in other packages.
"""
struct CaseData <: CaseDataType
    Case::CaseType
    Storyline::StorylineType
    Case_desc::CaseDescType
    T::TimeStructure
    Products::Array{Resource}
    GlobalData::Dict{Union{Symbol,String}, Union{Number,Dict}}
    Extra_case_data::Dict{String, ExtraCaseDataType}
end
