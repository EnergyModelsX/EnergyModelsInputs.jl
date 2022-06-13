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

#= function timeprofile(x::Vector{<:Real},T::TimeStructures.TimeStructure)
    if length(x) == T.len
        return TimeStructures.StrategicFixedProfile(x)
    else
        return TimeStructures.OperationalFixedProfile(x)
    end
end =#

function timeprofile(x::Array{<:Real,2},T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end

function timeprofile(x::AbstractArray{<:Real,2},T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end

function timeprofile(x::AbstractMatrix,T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end
function resource_dict(dic::Dict{String, Any},products)
    """ Converts the string inside a dict to elements of type Resource from the package EnergyModelsBase """
        new_dic=Dict()
        for resource ∈ products for (k,v) ∈ pairs(dic)
            if k == resource.id
                new_dic[resource] = v
            end
        end end 
        return new_dic
end
    
function resource_dict(dic::Dict{Symbol, Any},products)
    """ Converts the string inside a dict to elements of type Resource from the package EnergyModelsBase """
    new_dic=Dict()
    for resource ∈ products for (k,v) ∈ pairs(dic)
        if k == resource.id
            new_dic[resource] = v
        end
    end end 
    return new_dic
end
    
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