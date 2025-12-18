"""
    EMInp.create_single_data(
        data_type::Type{<:InvestmentData},
        element_type,
        element_data::Dict,
        case_data::AbstractCaseData,
        modeltype::EnergyModel,
    )

Returns investment data based on the chosen `data_type` and `modeltype`.

If the implemented `modeltype` is not an
[`AbstractInvestmentModel`](@extref EnergyModelsBase.AbstractInvestmentModel) the function
returns `nothing`.

In the case of an [`AbstractInvestmentModel`](@extref EnergyModelsBase.AbstractInvestmentModel),
it insteads returns either an instance of [`SingleInvData`](@extref EnergyModelsBase.SingleInvData)
(for all nodes except for `Storage` nodes and all transmission modes) or
[`StorageInvData`](@extref EnergyModelsBase.StorageInvData) (for storage nodes).
"""
function EMInp.create_single_data(
    data_type::Type{<:InvestmentData},
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    return nothing
end
function EMInp.create_single_data(
    data_type::Type{SingleInvData},
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::AbstractInvestmentModel,
)
    # Extract the time structure
    𝒯 = get_time_struct(case_data)
    dir_data = EMInp.data_path(case_data)

    # Create the investment data
    return SingleInvData(get_inv_data(element_type, element_data, dir_data, 𝒯))
end
function EMInp.create_single_data(
    data_type::Type{StorageInvData},
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::AbstractInvestmentModel,
)
    # Extract the time structure
    𝒯 = get_time_struct(case_data)
    dir_data = EMInp.data_path(case_data)

    # Create and fill a dictionary for the different fields of a storage investment data
    inv_data = Dict()
    for field ∈ ["charge", "level", "discharge"]
        if any(key -> occursin("invest_" * field, key), keys(element_data))
            inv_data[Symbol(field)] =
                get_inv_data(element_type, element_data, dir_data, 𝒯; str = field)
        end
    end
    return StorageInvData(; inv_data...)
end

"""
    get_inv_data(
        element_type,
        element_data::Dict,
        dir_data::String,
        𝒯::TimeStructure;
        str = nothing,
    )

Returns an [`AbstractInvData`](@extref EnergyModelsInvestments.AbstractInvData) for the given
`element_data` and potential capacity identified through the `string`.

# Arguments

- `element_type` is the type for which investment data should be created.
- `element_data::Dict` is the data set of the element
- `dir_data::String` is the absolute path of the main directory.
- `𝒯::TimeStructure` is the chosen time structure for creating the profiles

# Keyword Arguments

- `str = nothing` is a  used to define the additional string in the fieldname of the input
"""
function get_inv_data(
    element_type,
    element_data::Dict,
    dir_data::String,
    𝒯::TimeStructure;
    str = nothing,
)
    # Extract the investment mode and lifetime mode type for the given element
    lifetime_mode = get_lifetime_mode(element_data::Dict, str)
    inv_mode = get_inv_mode(element_data::Dict, str)

    # Create an array to be used for the creation of the investment data and push the
    # CAPEX and maximum installed capacity
    inv_data = []
    append!(inv_data, [time_profile(get_CAPEX(element_data::Dict, str), 𝒯, dir_data)])
    append!(inv_data, [time_profile(get_max_inst(element_data::Dict, str), 𝒯, dir_data)])

    # Add the initial capacity to the node, if present
    initial_cap = get_initial_cap(element_data::Dict, str)
    !isnothing(initial_cap) && append!(inv_data, [time_profile(initial_cap, 𝒯, dir_data)])

    # Create the investment mode and add it to the array
    inv_mode_opt = []
    for field ∈ INVMODEFIELDS_MAP[inv_mode]
        value = get_field(element_data, field, nothing, str)
        if !isnothing(value)
            append!(inv_mode_opt, [time_profile(value, 𝒯, dir_data)])
        else
            @warn(
                "Missing field $(field) in one of your node with investment type " *
                " $(string(inv_mode))",
            )
        end
    end
    append!(inv_data, [inv_mode(inv_mode_opt...)])

    # Create the lifetime mode and add it to the array
    if lifetime_mode != UnlimitedLife
        lifetime = time_profile(get_lifetime(element_data::Dict, str), 𝒯, dir_data)
        append!(inv_data, [lifetime_mode(lifetime)])
    else
        append!(inv_data, [lifetime_mode()])
    end

    # Return the investment data
    return inv_type(inv_data...)
end
