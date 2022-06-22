""" 
    timeprofile(x,T::TimeStructures.TimeStructure)

Transform a given input x into a Timeprofile as defines in the Timestructures package.
The type of timeprofile returned depends on the form of x

- Real                      -> FixedProfile
- Array{<:Real,1}           -> StrategicFixedProfile or OperationalFixedProfile; based on length of array
- Array{<:Real,2}           -> DynamicProfile
- AbstractArray{<:Real,2}   -> DynamicProfile
- AbstractMatrix            -> DynamicProfile
- Nothing                   -> FixedProfile(0)

"""
function timeprofile(x::Real,T::TimeStructures.TimeStructure)
return TimeStructures.FixedProfile(x)
end

function timeprofile(x::Array{<:Real,1},T::TimeStructures.TimeStructure)
    if length(x) == T.len
        return TimeStructures.StrategicFixedProfile(x)
    else
        return TimeStructures.OperationalFixedProfile(x)
    end
end

function timeprofile(x::Nothing,T::TimeStructures.TimeStructure)
    return TimeStructures.FixedProfile(0)
end

function timeprofile(x::Array{<:Real,2},T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end

function timeprofile(x::AbstractArray{<:Real,2},T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end

function timeprofile(x::AbstractMatrix,T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end

""" 
    resource_dict(dic::Dict{String, Any},products)

Converts the strings or symbols that are keys inside a dict to elements of type Resource from the package EnergyModelsBase.
"""
function resource_dict(dic::Dict{String, Any},products)
        new_dic=Dict()
        for resource ∈ products for (k,v) ∈ pairs(dic)
            if k == resource.id
                new_dic[resource] = v
            end
        end end 
        return new_dic
end
    
function resource_dict(dic::Dict{Symbol, Any},products)
    new_dic=Dict()
    for resource ∈ products for (k,v) ∈ pairs(dic)
        if k == resource.id
            new_dic[resource] = v
        end
    end end 
    return new_dic
end

""" 
input_shape(inp)

Transform the input into a Real or an Array of Real depending on the type of the input
"""
function input_shape(inp::Real)
    return inp
end

function input_shape(inp::Array{<:Real,1})
    return inp
end

function input_shape(inp::JSON3.Array)
    return copy(reduce(hcat,[Array(x) for x ∈ inp])') # the copy changes the type from a transpose to a matrice
end

function input_shape(inp::JSON3.Array{Int64})
    return [x for x ∈ inp] # the copy changes the type from a transpose to a matrice
end

function input_shape(inp::JSON3.Array{Float64})
    return [x for x ∈ inp] # the copy changes the type from a transpose to a matrice
end

function input_shape(x::Nothing)
    return nothing
end
