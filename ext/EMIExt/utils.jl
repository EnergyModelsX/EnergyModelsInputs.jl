"""
    get_field(element_data::Dict, field::String, str)
    get_field(element_data::Dict, field::String, default, str)

Returns a field value from `element_data`, optionally replacing the string `"capacity"` in
the `field` name with `str`.

If the `field` is not available within `element_data`, the function returns `default` if a
default is provided, and throws an `ArgumentError` otherwise, as the field is required.
"""
function get_field(element_data::Dict, field::String, str)
    key = isnothing(str) ? field : replace(field, "capacity" => str)
    haskey(element_data, key) || throw(
        ArgumentError("The required field `$(key)` is missing in the investment data."),
    )
    return element_data[key]
end
function get_field(element_data::Dict, field::String, default, str)
    key = isnothing(str) ? field : replace(field, "capacity" => str)
    return get(element_data, key, default)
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
    inv_mode_fields(::Type{BinaryInvestment})
    inv_mode_fields(::Type{DiscreteInvestment})
    inv_mode_fields(::Type{ContinuousInvestment})
    inv_mode_fields(::Type{SemiContinuousInvestment})
    inv_mode_fields(::Type{FixedInvestment})
    inv_mode_fields(::Type{SemiContinuousOffsetInvestment})

Returns the fields of an investment mode in the input files, *e.g.*, `invest_capacity_add`
for a [`BinaryInvestment`](@extref EnergyModelsInvestments.BinaryInvestment). The string
`capacity` in the field names is replaced by the capacity of the investment data in
[`get_inv_data`](@ref).
"""
inv_mode_fields(::Type{BinaryInvestment}) = ["invest_capacity_add"]
inv_mode_fields(::Type{DiscreteInvestment}) = ["invest_capacity_increment"]
inv_mode_fields(::Type{ContinuousInvestment}) =
    ["invest_capacity_min_add", "invest_capacity_max_add"]
inv_mode_fields(::Type{SemiContinuousInvestment}) =
    ["invest_capacity_min_add", "invest_capacity_max_add"]
inv_mode_fields(::Type{FixedInvestment}) = ["invest_capacity_add"]
inv_mode_fields(::Type{SemiContinuousOffsetInvestment}) =
    ["invest_capacity_min_add", "invest_capacity_max_add", "invest_capacity_CAPEX_offset"]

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
