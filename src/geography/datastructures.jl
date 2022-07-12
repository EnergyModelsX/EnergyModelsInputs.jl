""" Case description with Geography.jl

The structure contains the elemnts necessary to describe a case when using the Geography package. 

# Fields
**'Areas::Dict{Union{AbstractString,Symbol}, Dict}'** is a dictionary with the Area names
as keys and a dictionary with the coordinates (Latitude and Longitude) as a value.\n
**'Techs::Dict{Union{AbstractString,Symbol}, Array}'** Contains a dictionary with the Area
names as keys and an array of technologies contained in that area as a value.\n
**'Transmissions::Array{Dict}'** is an array of dictionaries for the transmission
lines. The dictionaries contains the information about start and end areas, the transmission
modes and if necessary, the extra data.\n

"""
struct GeoCaseDesc <: CaseDescType
    Areas::Dict{Union{AbstractString,Symbol}, Dict}
    Techs::Dict{Union{AbstractString,Symbol}, Array}
    Transmissions::Array{Dict}
end