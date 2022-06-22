""" Case Descritpoion with Geography

The structure contains the elemnts necessary to describe a case when using the Geography package. 

# Fields
**'Areas::Dict{Union{AbstractString,Symbol},Dict}'** Contains a dictionary with the Area names as keys and a dictionary with the coordinates (Latitude and Longitude) as a value
**'Techs::Dict{Union{AbstractString,Symbol},Array}'** Contains a dictionary with the Area names as keys and an array of technologies contained in that area as a value
**'Transmissions::Array{Dict}'** Contains an array of dictionaries for the transmission lines. The dictionaries contains the information about start and end areas, the transmission modes and if necessary, the extra data.

"""
struct GeoCaseDesc <: CaseDescType
    Areas::Dict{Union{AbstractString,Symbol},Dict}
    Techs::Dict{Union{AbstractString,Symbol},Array}
    Transmissions::Array{Dict}
end