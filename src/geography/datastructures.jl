#= struct GeoCaseDesc <: CaseDescType
    Areas::Dict{Geography.Area,Array}
    Transmissions::Array{Geography.Transmission}
end =#
struct GeoCaseDesc <: CaseDescType
    Areas::Dict{Union{AbstractString,Symbol},Dict}
    Techs::Dict{Union{AbstractString,Symbol},Array}
    Transmissions::Array{Dict}
end