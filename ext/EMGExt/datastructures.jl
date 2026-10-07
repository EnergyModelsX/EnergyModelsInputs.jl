"""
    abstract type AbstractGeoCaseDesc <: EMInp.AbstractCaseDesc

Abstract supertype for different case descriptions when incorporating geographical features.

!!! warning "Deprecated"
    `AbstractGeoCaseDesc` and its subtypes are deprecated and will be removed in the next
    breaking release. Use an `ElementCaseDesc` with an [`AreaTransDesc`](@ref) instead.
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

!!! warning "Deprecated"
    `GeoCaseDesc` is deprecated and will be removed in the next breaking release. Use an
    `ElementCaseDesc` with an [`AreaTransDesc`](@ref) instead.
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

!!! warning "Deprecated"
    `FVGeoCaseDesc` is deprecated and will be removed in the next breaking release. Use an
    `ElementCaseDesc` with an [`AreaTransDesc`](@ref) and a `FutureValueDesc` instead.
"""
struct FVGeoCaseDesc <: AbstractGeoCaseDesc
    areas::Dict{Union{AbstractString,Symbol},Dict}
    transmissions::Dict{Union{AbstractString,Symbol},Dict}
    fut_val::Dict{Any,Any}
end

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
    EMG.get_areas(case_desc::AbstractGeoCaseDesc)
    EMG.get_areas(case_desc::AreaTransDesc)
    EMG.get_areas(case_desc::ElementCaseDesc)
    EMG.get_areas(casedata::AbstractCaseData)

Returns the areas of the case or element description, or of the case description of the
case data. An `ElementCaseDesc` without an [`AreaTransDesc`](@ref) returns an empty
dictionary.
"""
EMG.get_areas(case_desc::AbstractGeoCaseDesc) = case_desc.areas
EMG.get_areas(case_desc::AreaTransDesc) = case_desc.areas
function EMG.get_areas(case_desc::ElementCaseDesc)
    desc = EMInp.get_element_desc(case_desc, AreaTransDesc)
    return isnothing(desc) ? Dict() : get_areas(desc)
end
EMG.get_areas(casedata::AbstractCaseData) = get_areas(EMInp.case_desc(casedata))

"""
    EMG.get_transmissions(case_desc::AbstractGeoCaseDesc)
    EMG.get_transmissions(case_desc::AreaTransDesc)
    EMG.get_transmissions(case_desc::ElementCaseDesc)
    EMG.get_transmissions(casedata::AbstractCaseData)

Returns the transmission corridors of the case or element description, or of the case
description of the case data. An `ElementCaseDesc` without an [`AreaTransDesc`](@ref)
returns an empty dictionary.
"""
EMG.get_transmissions(case_desc::AbstractGeoCaseDesc) = case_desc.transmissions
EMG.get_transmissions(case_desc::AreaTransDesc) = case_desc.transmissions
function EMG.get_transmissions(case_desc::ElementCaseDesc)
    desc = EMInp.get_element_desc(case_desc, AreaTransDesc)
    return isnothing(desc) ? Dict() : get_transmissions(desc)
end
EMG.get_transmissions(casedata::AbstractCaseData) =
    get_transmissions(EMInp.case_desc(casedata))
