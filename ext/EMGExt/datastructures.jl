"""
    abstract type AbstractGeoCaseDesc <: EMInp.AbstractCaseDesc

Abstract supertype for different case descriptions when incorporating geographical features.
"""
abstract type AbstractGeoCaseDesc <: EMInp.AbstractCaseDesc end

"""
    struct GeoCaseDesc <: AbstractGeoCaseDesc

Gase description of a case using the `EnergyModelsGeography` package for representing
geographical regions. The additional required data is represented by the fields `areas` and
`transmissiosn`

# Fields
- **`areas::Dict{Union{AbstractString,Symbol}, Dict}`** is a dictionary with the Area names
  as keys and a dictionary with the coordinates (Latitude and Longitude) as a value.
- **`techs::Dict{Union{AbstractString,Symbol}, Array}`** Contains a dictionary with the Area
  names as keys and an array of technologies contained in that area as a value.
- **`transmissions::Array{Dict}`** is an array of dictionaries for the transmission
  corridors. The dictionaries contains the information about start and end areas, the
  transmission modes and if necessary, the extra data.
"""
struct GeoCaseDesc <: AbstractGeoCaseDesc
    areas::Dict{Union{AbstractString,Symbol},Dict}
    transmissions::Dict{Union{AbstractString,Symbol},Dict}
end

"""
    EMG.get_areas(case_desc::GeoCaseDesc)

Returns the areas of the case description.
"""
EMG.get_areas(case_desc::GeoCaseDesc) = case_desc.areas

"""
    EMG.get_transmissions(case_desc::GeoCaseDesc)

Returns the transmission corridors of the case description.
"""
EMG.get_transmissions(case_desc::GeoCaseDesc) = case_desc.transmissions

"""
    EMG.case_desc(casedata::CaseData{<:AbstractGeoCaseDesc})

Returns the areas of the case case description of the case data.
"""
EMG.get_areas(casedata::CaseData{<:AbstractGeoCaseDesc}) = get_areas(EMInp.case_desc(casedata))

"""
    EMG.get_transmissions(casedata::CaseData{<:AbstractGeoCaseDesc})

Returns the transmission corridors of the case case description of the case data.
"""
EMG.get_transmissions(casedata::CaseData{<:AbstractGeoCaseDesc}) =
    get_transmissions(EMInp.case_desc(casedata))
