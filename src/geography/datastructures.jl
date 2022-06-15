#= struct GeoCaseDesc <: CaseDescType
    Areas::Dict{Geography.Area,Array}
    Transmissions::Array{Geography.Transmission}
end =#
struct GeoCaseDesc <: CaseDescType
    Areas::Dict{String,Dict}
    Techs::Dict{String,Array}
    Transmissions::Array{Dict}
end