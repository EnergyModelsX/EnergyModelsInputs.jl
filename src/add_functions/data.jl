"""
    create_data(
        element_type,
        element_data::Dict,
        case_data::AbstractCaseData,
        modeltype::EnergyModel,
    )

Returns a `Vector{Data}` consisting of all data for the specified `element_data`.
"""
function create_data(
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    extra_data = Data[]
    if "additional_data" ∈ keys(element_data) && !isnothing(element_data["additional_data"])
        for key ∈ element_data["additional_data"]
            if key ∈ keys(EXTDATA_MAP)
                data = create_single_data(
                    EXTDATA_MAP[key],
                    element_type,
                    element_data,
                    case_data,
                    modeltype,
                )
                !isnothing(data) && push!(extra_data, data)
            else
                @warn(
                    "The data type `$(key)` is missing from `EXTDATA_MAP`. " *
                    "It is hence not included.",
                )
            end
        end
    end
    T = isempty(extra_data) ? Data : typejoin(typeof.(extra_data)...)
    return Vector{T}(extra_data)
end

"""
    create_single_data(
        data_type::Type{<:EMB.Data},
        element_type,
        node_data::Dict,
        case_data::AbstractCaseData,
        modeltype::EnergyModel,
    )

The function is used to add the extra data of a node when using additional packages.
An example is `SingleInvData` when using `EnergyModelsInvestments`. The function is
redispatched over for use with specific packages.

When `data_type::Type{<:EmissionsData}`, the function calls the sub function
[`create_emission_data`](@ref) to add emissions related data types.

!!! note "Default method"
    We do not create a default method for this function. This implies that the user will
    receive a method error if he does not specify a corresponding function.
"""
function create_single_data(
    data_type::Type{<:EmissionsData},
    element_type,
    node_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    return create_emission_data(
        map_type(EMISSIONSDATA_MAP, node_data, "emissions_type"),
        element_type,
        node_data,
        case_data,
        modeltype,
    )
end

"""
    create_emission_data(
        data_type::Type{<:CaptureData},
        element_type,
        node_data::Dict,
        case_data::AbstractCaseData,
        modeltype::EnergyModel,
    )

The function is used to add the extra data related to capture of process and energy-related
emissions of a node.

When `data_type::Type{<:CaptureData}`, the function returns the corresponding
[`CaptureData`](@extref EnergyModelsBase.CaptureData) instance specified through `data_type`.
"""
function create_emission_data(
    data_type::Type{<:CaptureData},
    element_type,
    node_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the emission data
    return data_type(
        Dict{ResourceEmit,TimeProfile}(
            resource_dict(Dict(node_data["emissions_process"]), 𝒫, 𝒯, dir_data),
        ),
        Float64(node_data["emissions_CO2_capture"]),
    )
end
"""
When `data_type::Type{CaptureEnergyEmissions}`, the function returns
[`CaptureEnergyEmissions`](@extref EnergyModelsBase.CaptureEnergyEmissions) either with or
without process emissions, depending on the specified input.
"""
function create_emission_data(
    data_type::Type{CaptureEnergyEmissions},
    element_type,
    node_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the emission data
    if "emissions_process" ∈ keys(node_data)
        return CaptureEnergyEmissions(
            Dict{ResourceEmit,TimeProfile}(
                resource_dict(Dict(node_data["emissions_process"]), 𝒫, 𝒯, dir_data),
            ),
            Float64(node_data["emissions_CO2_capture"]),
        )
    else
        return CaptureEnergyEmissions(Float64(node_data["emissions_CO2_capture"]))
    end
end

"""
When `data_type::Type{EmissionsProcess}`, the function returns either
[`EmissionsProcess`](@extref EnergyModelsBase.EmissionsProcess) if the input yaml file
includes the field `emissions_process` or
[`EmissionsEnergy`](@extref EnergyModelsBase.EmissionsEnergy).
"""
function create_emission_data(
    data_type::Type{EmissionsProcess},
    element_type,
    node_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the emission data
    if "emissions_process" ∈ keys(node_data)
        return EmissionsProcess(
            Dict{ResourceEmit,TimeProfile}(
                resource_dict(Dict(node_data["emissions_process"]), 𝒫, 𝒯, dir_data),
            ),
        )
    else
        return EmissionsEnergy()
    end
end

"""
When `data_type::Type{EmissionsEnergy}`, the function returns
[`EmissionsEnergy`](@extref EnergyModelsBase.EmissionsEnergy).
"""
function create_emission_data(
    data_type::Type{EmissionsEnergy},
    element_type,
    node_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    return EmissionsEnergy()
end
