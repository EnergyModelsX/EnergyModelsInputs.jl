"""
    struct GeoCaseDesc <: INP.AbstractCaseDesc

Gase description of a case using the `EnergyModelsGeography` package for representing
geographical regions. The additional required data is represented by the fields `areas` and
`transmissiosn`

# Fields
- **'areas::Dict{Union{AbstractString,Symbol}, Dict}'** is a dictionary with the Area names
  as keys and a dictionary with the coordinates (Latitude and Longitude) as a value.
- **'techs::Dict{Union{AbstractString,Symbol}, Array}'** Contains a dictionary with the Area
  names as keys and an array of technologies contained in that area as a value.
- **'transmissions::Array{Dict}'** is an array of dictionaries for the transmission
  corridors. The dictionaries contains the information about start and end areas, the
  transmission modes and if necessary, the extra data.
"""
struct GeoCaseDesc <: INP.AbstractCaseDesc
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
    struct CaseDataGeo <: INP.AbstractCaseData

Defines all the necessary data for running the case.

# Fields
- **`case::INP.AbstractCase`** is the used case.
- **`storyline::INP.AbstractStoryline`** is the used `Storyline`.
- **`case_desc::GeoCaseDesc`** is the description of the case, incl. technologies and
  included areas.
- **`time_structure::TimeStructure`** is the used `Timestructure`.
- **`modeltype::EnergyModel`** is the model type use in the analysis.
- **`extra_case_data::Dict{String,INP.AbstractExtraCaseData}`** can be used to define extra
    case data needed in other packages.
"""
struct CaseDataGeo <: INP.AbstractCaseData
    case::INP.AbstractGeoCase
    storyline::INP.AbstractStoryline
    case_desc::GeoCaseDesc
    time_structure::TimeStructure
    products::Array{Resource}
    modeltype::EnergyModel
    extra_case_data::Vector{INP.AbstractExtraCaseData}
end

"""
    EMG.case_desc(casedata::CaseDataGeo)

Returns the areas of the case case description of the case data.
"""
EMG.get_areas(casedata::CaseDataGeo) = get_areas(INP.case_desc(casedata))

"""
    EMG.get_transmissions(casedata::CaseDataGeo)

Returns the transmission corridors of the case case description of the case data.
"""
EMG.get_transmissions(casedata::CaseDataGeo) = get_transmissions(INP.case_desc(casedata))
