"""
    struct FutureValueDesc <: EMInp.AbstractElementDesc

Element description of the future values of a case. It requires the creation of `Node`s.

## Fields
- **`fut_val::Dict{Union{AbstractString,Symbol},Dict}`** is the dictionary of future value
  types present in the case study.
"""
struct FutureValueDesc <: EMInp.AbstractElementDesc
    fut_val::Dict{Union{AbstractString,Symbol},Dict}
end

"""
    EMInp.requires(::Type{FutureValueDesc})

A [`FutureValueDesc`](@ref) requires the creation of `Node`s, either directly or within
areas.
"""
EMInp.requires(::Type{FutureValueDesc}) = (EMB.Node,)

"""
    EMInp.element_order(::Type{FutureValueDesc})

A [`FutureValueDesc`](@ref) is placed after the nodes, links, areas, and transmission
corridors (30).
"""
EMInp.element_order(::Type{FutureValueDesc}) = 30

"""
    EMRH.get_future_value(case_desc::AbstractCaseDesc)
    EMRH.get_future_value(case_desc::FutureValueDesc)
    EMRH.get_future_value(case_desc::ElementCaseDesc)

Returns the future values of the case or element description. An `ElementCaseDesc` without
a [`FutureValueDesc`](@ref) returns an empty dictionary.
"""
EMRH.get_future_value(case_desc::AbstractCaseDesc) = case_desc.fut_val
EMRH.get_future_value(case_desc::FutureValueDesc) = case_desc.fut_val
function EMRH.get_future_value(case_desc::ElementCaseDesc)
    desc = EMInp.get_element_desc(case_desc, FutureValueDesc)
    return isnothing(desc) ? Dict() : get_future_value(desc)
end
