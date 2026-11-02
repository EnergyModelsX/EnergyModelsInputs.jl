"""
    get_field(element_data::Dict, field::String, default, str=nothing)

Returns a field value from `element_data`, optionally replacing the string `"capacity"` in
the `field` name with `str`.

If the `field` is not available within `element_data`, it returns the specified `default`.
"""
function get_field(element_data::Dict, field::String, default, str)
    return get(
        element_data,
        (isnothing(str) ? field : replace(field, "capacity" => str)),
        default,
    )
end

"""
    get_lifetime_mode(element_data::Dict, str)

Returns the lifetime mode for a given capacity `str` of an element described through
`element_data`.

If no lifetime mode is specified, it utilizes
[`UnlimitedLife`](@extref EnergyModelsInvestments.UnlimitedLife).
"""
function get_lifetime_mode(element_data::Dict, str)
    field = "invest_capacity_lifetime_mode"
    return EMInp.map_type(
        LIFEMODE_MAP,
        get_field(element_data, field, "Unlimited", str),
        isnothing(str) ? field : replace(field, "capacity" => str),
    )
end

"""
    get_inv_mode(element_data::Dict, str)

Returns the investment mode for a given capacity `str` of an element described through
`element_data`.

If no investment mode is specified, it utilizes
[`ContinuousInvestment`](@extref EnergyModelsInvestments.ContinuousInvestment).
"""
function get_inv_mode(element_data::Dict, str)
    field = "invest_capacity_investment_mode"
    return EMInp.map_type(
        INVTYPE_MAP,
        get_field(element_data, field, "Continuous", str),
        isnothing(str) ? field : replace(field, "capacity" => str),
    )
end

"""
    get_CAPEX(element_data::Dict, str)

Returns the CAPEX value for a given capacity `str` of an element described through
`element_data`. A missing field results in a warning, as the CAPEX is then set to 0.
"""
function get_CAPEX(element_data::Dict, str)
    capex = get_field(element_data, "invest_capacity_CAPEX", nothing, str)
    isnothing(capex) && @warn(
        "The field `invest_$(something(str, "capacity"))_CAPEX` is missing in the " *
        "investment data. It is hence set to 0.",
    )
    return capex
end

"""
    get_max_inst(element_data::Dict, str)

Returns the maximum installed investment capacity for a given capacity `str` of an element
described through `element_data`. A missing field results in a warning, as the maximum
installed capacity is then set to 0.
"""
function get_max_inst(element_data::Dict, str)
    max_inst = get_field(element_data, "invest_capacity_max_installed", nothing, str)
    isnothing(max_inst) && @warn(
        "The field `invest_$(something(str, "capacity"))_max_installed` is missing in " *
        "the investment data. It is hence set to 0.",
    )
    return max_inst
end

"""
    get_initial_cap(element_data::Dict, str)

Returns the initial capacity for a given capacity `str` of an element described through `element_data`.
"""
function get_initial_cap(element_data::Dict, str)
    return get_field(element_data, "invest_capacity_initial", nothing, str)
end

"""
    get_lifetime(element_data::Dict, str)

Returns the lifetime for a given capacity `str` of an element described through `element_data`.
"""
function get_lifetime(element_data::Dict, str)
    return get_field(element_data, "invest_capacity_lifetime", nothing, str)
end

"""
    inv_type(capex::TimeProfile, max_inst::TimeProfile, inv_mode::Investment, life_mode::LifetimeMode)
    inv_type(capex::TimeProfile, max_inst::TimeProfile, initial::TimeProfile, inv_mode::Investment, life_mode::LifetimeMode)

Returns either [`NoStartInvData`](@extref EnergyModelsInvestments.NoStartInvData) or
[`StartInvData`](@extref EnergyModelsInvestments.StartInvData) for a given input structure.
The argument order determines whether `NoStartInvData` or `StartInvData` will be created.
"""
function inv_type(
    capex::TimeProfile,
    max_inst::TimeProfile,
    inv_mode::Investment,
    life_mode::LifetimeMode,
)
    return NoStartInvData(capex, max_inst, inv_mode, life_mode)
end
function inv_type(
    capex::TimeProfile,
    max_inst::TimeProfile,
    initial::TimeProfile,
    inv_mode::Investment,
    life_mode::LifetimeMode,
)
    return StartInvData(capex, max_inst, initial, inv_mode, life_mode)
end
