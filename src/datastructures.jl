abstract type StorylineType end
abstract type NodeType end
abstract type CaseDataType end
abstract type CaseDescType end 
abstract type CaseType end # case type used to dispatch over functionswhen doing sensitivities for example
abstract type ExtraCaseDataType end

struct Storyline <: StorylineType #Scenario when we don't use geography
    Name::String
end

struct Storyline1 <: StorylineType #Scenario when we don't use geography
    Name::String
end

struct Storyline2 <: StorylineType #Scenario when we don't use geography
    Name::String
end

struct Storyline3 <: StorylineType #Scenario when we don't use geography
    Name::String
end

struct Storyline4 <: StorylineType #Scenario when we don't use geography
    Name::String
end

struct CaseDesc <: CaseDescType
    Techs::Array
end

struct BaseCase <: CaseType end 

#= struct Scenario3 <: ScenarioType #scenarios in the case where we use geographjy
    Name::String
    Areas::String
    Techs_Areas::Dict
end =#
struct EmptyExtraCaseData <: ExtraCaseDataType end

struct CaseData <: CaseDataType
Case::CaseType
Storyline::StorylineType
CaseDesc::CaseDescType
Types::Dict
T::TimeStructures.TimeStructure
ExtraCaseData::Dict{String,ExtraCaseDataType}
end