"""
    abstract type AbstractGeoCaseDesc <: EMInp.AbstractCaseDesc

Abstract supertype for different case descriptions when incorporating geographical features.
"""
abstract type AbstractGeoCaseDesc <: EMInp.AbstractCaseDesc end

"""
    struct GeoCaseDesc <: AbstractGeoCaseDesc

Description of the energy system in the case using the `EnergyModelsGeography` package for
representing geographical regions. The additional required data is represented by the fields
`areas` and `transmissions`.

# Fields
- **`areas::Dict{Union{AbstractString,Symbol}, Dict}`** is a dictionary of the areas present
  in the case study. The individual areas have their own local energy system
- **`transmissions::Dict{Union{AbstractString,Symbol}, Dict}`** is the dictionary of the
  transmission corridors in the case study. The subdictionaries contains the information
  about start and end areas, the transmission modes and if necessary, the extra data.
"""
struct GeoCaseDesc <: AbstractGeoCaseDesc
    areas::Dict{Union{AbstractString,Symbol},Dict}
    transmissions::Dict{Union{AbstractString,Symbol},Dict}
end

"""
    struct FVGeoCaseDesc <: AbstractGeoCaseDesc

Description of the energy system in the case using the `EnergyModelsGeography` package for
representing geographical regions. The additional required data is represented by the fields
`areas`, `transmissions`, and `fut_val`.

# Fields
- **`areas::Dict{Union{AbstractString,Symbol}, Dict}`** is a dictionary of the areas present
  in the case study. The individual areas have their own local energy system
- **`transmissions::Dict{Union{AbstractString,Symbol}, Dict}`** is the dictionary of the
  transmission corridors in the case study. The subdictionaries contains the information
  about start and end areas, the transmission modes and if necessary, the extra data.
- **`fut_val::Dict{Any, Any}`** is the dictionary of future value types present in the case
  study.
"""
struct FVGeoCaseDesc <: AbstractGeoCaseDesc
    areas::Dict{Union{AbstractString,Symbol},Dict}
    transmissions::Dict{Union{AbstractString,Symbol},Dict}
    fut_val::Dict{Any,Any}
end

"""
    EMG.get_areas(case_desc::AbstractGeoCaseDesc)

Returns the areas of the case description.
"""
EMG.get_areas(case_desc::AbstractGeoCaseDesc) = case_desc.areas

"""
    EMG.get_transmissions(case_desc::AbstractGeoCaseDesc)

Returns the transmission corridors of the case description.
"""
EMG.get_transmissions(case_desc::AbstractGeoCaseDesc) = case_desc.transmissions

"""
    EMG.get_areas(casedata::CaseData{<:AbstractGeoCaseDesc})

Returns the areas of the case description of the case data.
"""
EMG.get_areas(casedata::CaseData{<:AbstractGeoCaseDesc}) = get_areas(EMInp.case_desc(casedata))

"""
    EMG.get_transmissions(casedata::CaseData{<:AbstractGeoCaseDesc})

Returns the transmission corridors of the case description of the case data.
"""
EMG.get_transmissions(casedata::CaseData{<:AbstractGeoCaseDesc}) =
    get_transmissions(EMInp.case_desc(casedata))
