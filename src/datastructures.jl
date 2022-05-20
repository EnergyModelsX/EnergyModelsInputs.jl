abstract type ScenarioType end

abstract type NodeType end

abstract type CaseDataType end

struct Scenario <: ScenarioType #Scenario when we don't use geography
    Name::String
    Techs::Array
end

struct Scenario1 <: ScenarioType #Scenario when we don't use geography
    Name::String
    Techs::Array
end

struct Scenario2 <: ScenarioType #Scenario when we don't use geography
    Name::String
    Techs::Array
end

struct Scenario3 <: ScenarioType #Scenario when we don't use geography
    Name::String
    Techs::Array
end


#= struct Scenario3 <: ScenarioType #scenarios in the case where we use geographjy
    Name::String
    Areas::String
    Techs_Areas::Dict
end =#


struct CaseData <: CaseDataType
Scenario::ScenarioType
Types::Dict
T::TimeStructures.TimeStructure
end