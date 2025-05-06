"""
    INP.create_single_data(
        data_type::Type{<:InvestmentData},
        element_type,
        element_data::Dict,
        case_data::AbstractCaseData,
        modeltype::EnergyModel,
    )

The function is used to add the extra data of a node when using the InvestmentModels package.

"""
function INP.create_single_data(
    data_type::Type{<:InvestmentData},
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    return nothing
end
function INP.create_single_data(
    data_type::Type{InvestmentData},
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::AbstractInvestmentModel,
)
    # Extract the time structure
    𝒯 = get_time_struct(case_data)

    invdata_input, start_cap = get_invdata_input(element_type, element_data, 𝒯)

    return SingleInvData(invdata_input...)
end

"""
    INP.create_single_data(
        data_type::Type{StorageInvData},
        element_type::Type{<:Storage},
        element_data::Dict,
        case_data::AbstractCaseData,
        modeltype::AbstractInvestmentModel,
    )

The function is used to create the extra data of a [`Storage`](@extref EnergyModelsBase.Storage)
node when using the `EnergyModelsInvestments` package.
"""
function INP.create_single_data(
    data_type::Type{StorageInvData},
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::AbstractInvestmentModel,
)
    # Extract the time structure
    𝒯 = get_time_struct(case_data)

    storinvdata_input = Dict()
    for input_type ∈ ["charge", "discharge", "level"]
        if any(key -> occursin("invest_" * input_type, key), keys(element_data))
            invdata_input, start_cap =
                get_invdata_input(element_type, element_data, 𝒯; str = input_type)

            if start_cap == true
                storinvdata_input[Symbol(input_type)] = StartInvData(invdata_input...)
            else
                storinvdata_input[Symbol(input_type)] = NoStartInvData(invdata_input...)
            end
        end
    end
    return StorageInvData(; storinvdata_input...)
end

"""
    get_invdata_input(element_type, element_data, 𝒯; str=nothing)

The function is used to retrieve the input investment data that isneeded to create the InvestmentData instance.
inputs:
    -element_data: investment data for the given node
    -𝒯: timestructure
    -str: keyword argument used to define the additional string in the fieldname of the input
    -nodetype: the type of the node, used for multiple dispatch
outputs:
    -invdata_input:
    -start_cap:
"""
function get_invdata_input(element_type, element_data, 𝒯; str = nothing)
    invest_lifetime_mode = get_lifetime_mode(element_data; str)

    inv_mode = get_inv_mode(element_data; str)
    inv_mode_fields = INVMODEFIELDS_MAP[INVTYPE_MAP[inv_mode]]

    inv_mode_opt = []
    for field ∈ inv_mode_fields
        value = get_field(element_data, field, nothing; str)
        if !isnothing(value)
            push!(inv_mode_opt, time_profile(value, 𝒯))
        else
            @warn(
                "Missing field $(field) in one of your node with investment type " *
                " $(string(INVTYPE_MAP[inv_mode]))",
            )
        end
    end

    b_start_cap = false
    invdata_input = []
    push!(invdata_input, time_profile(get_CAPEX(element_data; str), 𝒯)) # capex
    push!(invdata_input, time_profile(get_max_inst(element_data; str), 𝒯)) # max_inst

    start_cap = get_start_cap(element_data; str)
    if !isnothing(start_cap)
        b_start_cap = true
        push!(invdata_input, time_profile(init_capstart(start_cap), 𝒯)) # initial
    end
    push!(invdata_input, INVTYPE_MAP[inv_mode](inv_mode_opt...)) # investment mode
    if LIFEMODE_MAP[invest_lifetime_mode] != UnlimitedLife
        lifetime = time_profile(get_lifetime(element_data; str), 𝒯)
        push!(invdata_input, LIFEMODE_MAP[invest_lifetime_mode](lifetime)) #lifemode
    end

    return invdata_input, start_cap
end

"""
    get_field(element_data, field::String, default; str=nothing)

Retrieve a field value from `element_data`, optionally replacing "capacity" in the field name with `str`.
"""
function get_field(element_data, field::String, default; str = nothing)
    return get(
        element_data,
        (isnothing(str) ? field : replace(field, "capacity" => str)),
        default,
    )
end

"""
    get_lifetime_mode(element_data; str)

Get the lifetime mode for a node, defaulting to "Unlimited".
"""
function get_lifetime_mode(element_data; str)
    return get_field(
        element_data,
        "invest_capacity_lifetime_mode",
        "Unlimited";
        str,
    )
end

"""
    get_inv_mode(element_data; str)

Get investment mode of a node, defaulting to "Continuous".
"""
function get_inv_mode(element_data; str)
    return get_field(
        element_data,
        "invest_capacity_investment_mode",
        "Continuous";
        str,
    )
end

"""
    get_CAPEX(element_data; str)

Get the CAPEX of a node.
"""
function get_CAPEX(element_data; str)
    return get_field(element_data, "invest_capacity_CAPEX", nothing; str)
end

"""
    get_max_inst(element_data; str)

Get the maximum installed investment capacity of a node.
"""
function get_max_inst(element_data; str)
    return get_field(element_data, "invest_capacity_max_installed", nothing; str)
end

"""
    get_start_cap(element_data; str)

Get the starting investment capacity of a node.
"""
function get_start_cap(element_data; str)
    return get_field(element_data, "invest_capacity_initial", nothing; str)
end

"""
    get_lifetime(element_data; str)

Get the lifetime of a node.
"""
function get_lifetime(element_data; str)
    return get_field(element_data, "invest_capacity_lifetime", nothing; str)
end
