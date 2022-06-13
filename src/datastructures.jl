abstract type StorylineType end

abstract type NodeType end

abstract type CaseDataType end

struct Storyline <: StorylineType #Scenario when we don't use geography
    Name::String
    Techs::Array
end

struct Storyline1 <: StorylineType #Scenario when we don't use geography
    Name::String
    Techs::Array
end

struct Storyline2 <: StorylineType #Scenario when we don't use geography
    Name::String
    Techs::Array
end

struct Storyline3 <: StorylineType #Scenario when we don't use geography
    Name::String
    Techs::Array
end

struct Storyline4 <: StorylineType #Scenario when we don't use geography
    Name::String
    Techs::Array
end


#= struct Scenario3 <: ScenarioType #scenarios in the case where we use geographjy
    Name::String
    Areas::String
    Techs_Areas::Dict
end =#


struct CaseData <: CaseDataType
Storyline::StorylineType
Types::Dict
T::TimeStructures.TimeStructure
end