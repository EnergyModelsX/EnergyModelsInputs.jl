"""
    struct AreaTransDesc <: EMInp.AbstractElementDesc

Element description of the areas and the transmission corridors of a case. Each area
includes its own nodes and links.

## Fields
- **`areas::Dict{Union{AbstractString,Symbol},Dict}`** is a dictionary of the areas present
  in the case study. The individual areas have their own local energy system.
- **`transmissions::Dict{Union{AbstractString,Symbol},Dict}`** is the dictionary of the
  transmission corridors in the case study. The subdictionaries contain the information
  about start and end areas, the transmission modes and if necessary, the extra data.

!!! tip "Constructor"
    The constructor `AreaTransDesc(data::Dict)` extracts the values of the keys `"areas"`
    and `"transmissions"` from `data`. Missing keys result in empty dictionaries.
"""
struct AreaTransDesc <: EMInp.AbstractElementDesc
    areas::Dict{Union{AbstractString,Symbol},Dict}
    transmissions::Dict{Union{AbstractString,Symbol},Dict}
end
AreaTransDesc(data::Dict) = AreaTransDesc(
    copy(get(data, "areas", Dict())),
    copy(get(data, "transmissions", Dict())),
)

"""
    EMInp.is_valid(::Type{AreaTransDesc}, ::EMInp.AbstractInputCase)
    EMInp.is_valid(::Type{AreaTransDesc}, ::AbstractGeoInputCase)

An [`AreaTransDesc`](@ref) is only valid for an `AbstractGeoInputCase`.
"""
EMInp.is_valid(::Type{AreaTransDesc}, ::EMInp.AbstractInputCase) = false
EMInp.is_valid(::Type{AreaTransDesc}, ::AbstractGeoInputCase) = true

"""
    EMInp.element_order(::Type{AreaTransDesc})

An [`AreaTransDesc`](@ref) is placed at the position of a `NodeLinkDesc` (10).
"""
EMInp.element_order(::Type{AreaTransDesc}) = 10

"""
    EMG.get_areas(case_desc::AreaTransDesc)
    EMG.get_areas(case_desc::ElementCaseDesc)
    EMG.get_areas(casedata::AbstractCaseData)

Returns the areas of the element or case description, or of the case description of the
case data. An `ElementCaseDesc` without an [`AreaTransDesc`](@ref) returns an empty
dictionary.
"""
EMG.get_areas(case_desc::AreaTransDesc) = case_desc.areas
function EMG.get_areas(case_desc::ElementCaseDesc)
    desc = EMInp.get_element_desc(case_desc, AreaTransDesc)
    return isnothing(desc) ? Dict() : get_areas(desc)
end
EMG.get_areas(casedata::AbstractCaseData) = get_areas(EMInp.case_desc(casedata))

"""
    EMG.get_transmissions(case_desc::AreaTransDesc)
    EMG.get_transmissions(case_desc::ElementCaseDesc)
    EMG.get_transmissions(casedata::AbstractCaseData)

Returns the transmission corridors of the element or case description, or of the case
description of the case data. An `ElementCaseDesc` without an [`AreaTransDesc`](@ref)
returns an empty dictionary.
"""
EMG.get_transmissions(case_desc::AreaTransDesc) = case_desc.transmissions
function EMG.get_transmissions(case_desc::ElementCaseDesc)
    desc = EMInp.get_element_desc(case_desc, AreaTransDesc)
    return isnothing(desc) ? Dict() : get_transmissions(desc)
end
EMG.get_transmissions(casedata::AbstractCaseData) =
    get_transmissions(EMInp.case_desc(casedata))
