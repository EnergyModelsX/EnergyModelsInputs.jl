"""
    GeoCaseDesc <: CEM.AbstractCaseDesc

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
struct GeoCaseDesc <: CEM.AbstractCaseDesc
    areas::Dict{Union{AbstractString,Symbol},Dict}
    techs::Dict{Union{AbstractString,Symbol},Array}
    transmissions::Array{Dict}
end

"""
    areas(case_desc::GeoCaseDesc)

Returns the areas of the case description.
"""
areas(case_desc::GeoCaseDesc) = case_desc.areas

"""
    transmissions(case_desc::GeoCaseDesc)

Returns the transmission corridors of the case description.
"""
transmissions(case_desc::GeoCaseDesc) = case_desc.transmissions

"""
    CaseDataGeo <: CEM.AbstractCaseData

Defines all the necessary data for running the case.

# Fields
- **`case::CEM.AbstractCase`** is the used case.
- **`storyline::CEM.AbstractStoryline`** is the used `Storyline`.
- **`case_desc::GeoCaseDesc`** is the description of the case, incl. technologies and
  included areas.
- **`time_structure::TimeStructure`** is the used `Timestructure`.
- **`global_data::Dict{Union{Symbol,String}`,Union{Number,Dict}}**
- **`extra_case_data::Dict{String,CEM.AbstractExtraCaseData}`** can be used to define extra
    case data needed in other packages.
"""
struct CaseDataGeo <: CEM.AbstractCaseData
    case::CEM.AbstractCase
    storyline::CEM.AbstractStoryline
    case_desc::GeoCaseDesc
    time_structure::TimeStructure
    products::Array{Resource}
    global_data::Dict{Union{Symbol,String},Union{Number,Dict}}
    extra_case_data::Dict{String,CEM.AbstractExtraCaseData}
end

"""
    case_desc(casedata::CaseDataGeo)

Returns the areas of the case case description of the case data.
"""
areas(casedata::CaseDataGeo) = areas(CEM.case_desc(casedata))

"""
    transmissions(casedata::CaseDataGeo)

Returns the transmission corridors of the case case description of the case data.
"""
transmissions(casedata::CaseDataGeo) = transmissions(CEM.case_desc(casedata))
