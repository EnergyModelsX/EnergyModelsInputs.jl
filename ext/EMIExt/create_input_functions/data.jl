"""
    initial(data::StartInvData)

Get the initial field of a `StartInvData`.
"""
function initial(data::StartInvData)
    return data.initial
end

"""
    input_map(data::SingleInvData)
    input_map(data::StorageInvData)
    input_map(data::EMI.AbstractInvData, prefix::String)

Create a map of functions that can be used to generate the fields of an `InvestmentData`.
"""
function EMInp.input_map(data::SingleInvData)
    return OrderedDict{String,Any}(
        key => x -> val(x.cap) for (key, val) ∈ input_map(data.cap, "invest_capacity")
    )
end
function EMInp.input_map(data::StorageInvData)
    map = OrderedDict{String,Any}()
    if !isnothing(data.charge)
        for (key, val) ∈ input_map(data.charge, "invest_charge")
            map[key] = x -> val(x.charge)
        end
    end
    if !isnothing(data.level)
        for (key, val) ∈ input_map(data.level, "invest_level")
            map[key] = x -> val(x.level)
        end
    end
    if !isnothing(data.discharge)
        for (key, val) ∈ input_map(data.discharge, "invest_discharge")
            map[key] = x -> val(x.discharge)
        end
    end
    return map
end
function input_map(data::EMI.AbstractInvData, prefix::String)
    map = OrderedDict{String,Any}()
    map[prefix*"_CAPEX"] = EMI.capex
    map[prefix*"_max_installed"] = EMI.max_installed

    # Add investment mode fields
    invmode = investment_mode(data)
    map[prefix*"_investment_mode"] =
        _ -> Symbol(EMInp.find_first_key(INVTYPE_MAP, v -> isa(invmode, v)))
    add_investment_mode_fields!(map, invmode, prefix)

    if isa(data, StartInvData)
        map[prefix*"_initial"] = initial
    elseif isa(data, NoStartInvData)
        map[prefix*"_initial"] = _ -> nothing
    end

    # Add lifetime mode fields
    lifetimemode = EMI.lifetime_mode(data)
    map[prefix*"_lifetime_mode"] =
        _ -> Symbol(EMInp.find_first_key(LIFEMODE_MAP, v -> isa(lifetimemode, v)))
    if !isa(lifetimemode, UnlimitedLife)
        map[prefix*"_lifetime"] = EMI.lifetime
    end

    return map
end

"""
    add_investment_mode_fields!(map::OrderedDict, mode::Union{FixedInvestment,BinaryInvestment}, prefix::String)
    add_investment_mode_fields!(map::OrderedDict, mode::DiscreteInvestment, prefix::String)
    add_investment_mode_fields!(map::OrderedDict, mode::Union{SemiContiInvestment,ContinuousInvestment}, prefix::String)
    add_investment_mode_fields!(map::OrderedDict, mode::SemiContinuousOffsetInvestment, prefix::String)

Add investment mode fields to the `map`.
"""
function add_investment_mode_fields!(
    map::OrderedDict,
    ::Union{FixedInvestment,BinaryInvestment},
    prefix::String,
)
    map[prefix*"_add"] = EMI.invest_capacity
end
function add_investment_mode_fields!(map::OrderedDict, ::DiscreteInvestment, prefix::String)
    map[prefix*"_increment"] = EMI.increment
end
function add_investment_mode_fields!(
    map::OrderedDict,
    ::Union{SemiContiInvestment,ContinuousInvestment},
    prefix::String,
)
    map[prefix*"_min_add"] = EMI.min_add
    map[prefix*"_max_add"] = EMI.max_add
end
function add_investment_mode_fields!(
    map::OrderedDict,
    ::SemiContinuousOffsetInvestment,
    prefix::String,
)
    map[prefix*"_min_add"] = EMI.min_add
    map[prefix*"_max_add"] = EMI.max_add
    map[prefix*"_CAPEX_offset"] = EMI.capex_offset
end
