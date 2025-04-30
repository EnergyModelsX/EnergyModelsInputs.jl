"""
    create_extradatas(element, nodetype, modeltype::EnergyModel, case)

The function is used to create the empty extra data array of a element and filling it with the
correct data when using additional packages.
"""
function create_extradatas(element, elementtype, modeltype::EnergyModel, casedata)
    extra_data = Data[]
    if "additional_data" ∈ keys(element) && !isnothing(element["additional_data"])
        for key ∈ element["additional_data"]
            if key ∈ keys(EXTRADATA_MAP)
                extra_data = create_single_extradata(
                    extra_data,
                    casedata,
                    element,
                    elementtype,
                    modeltype,
                    EXTRADATA_MAP[key],
                    case(casedata),
                )
            else
                @warn(
                    "The datatype for $(key) is missing from `EXTRADATA_MAP`" *
                    "It is hence not included",
                )
            end
        end
    end
    return extra_data
end

"""
    create_single_extradata(
        extra_data,
        casedata,
        nodedata,
        nodetype,
        modeltype::EnergyModel,
        datatype::Type{<:EMB.Data},
        casetype,
    )

The function is used to add the extra data of a node when using additional packages.
An example is `ExtraInvData` when using `EnergyModelsInvestments`. The function is
redipatched over for use with specific packages.
"""
function create_single_extradata(
    extra_data,
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype,
    casetype,
)
    return extra_data
end

"""
When `datatype::Type{<:EmissionsData}`, the function calls the sub function
[`create_single_emissionsdata`](@ref) to add emissions related data types.
"""
function create_single_extradata(
    extra_data,
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{<:EmissionsData},
    casetype,
)
    emdata_type = EMISSIONSDATA_MAP[nodedata["emissions_type"]]
    emission_data = create_single_emissionsdata(
        casedata,
        nodedata,
        nodetype,
        modeltype,
        emdata_type,
        case(casedata),
    )

    push!(extra_data, emission_data)

    return extra_data
end

"""
    create_single_emissionsdata(
        casedata,
        nodedata,
        nodetype,
        modeltype::EnergyModel,
        datatype::Type{<:CaptureData},
        casetype,
    )

The function is used to add the extra data related to capture of process and energy-related
emissions of a node.

When `datatype::Type{<:CaptureData}`, the function returns the corresponding `CaptureData`
instance specified in `datatype`
"""
function create_single_emissionsdata(
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{<:CaptureData},
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the emission data
    return datatype(
        Dict{ResourceEmit,TimeProfile}(
                resource_dict(Dict(nodedata["emissions_process"]), 𝒫, 𝒯),
        ),
        nodedata["emissions_CO2_capture"],
    )
end
"""
When `datatype::Type{CaptureEnergyEmissions}`, the function returns a `CaptureEnergyEmissions`
either with, or without process emissions, depending on the specified input.
"""
function create_single_emissionsdata(
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{CaptureEnergyEmissions},
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the emission data
    if "emissions_process" ∈ keys(nodedata)
        return CaptureEnergyEmissions(
            Dict{ResourceEmit,TimeProfile}(
                resource_dict(Dict(nodedata["emissions_process"]), 𝒫, 𝒯),
            ),
            nodedata["emissions_CO2_capture"],
        )
    else
        return CaptureEnergyEmissions(nodedata["emissions_CO2_capture"])
    end
end

"""
When `datatype::Type{EmissionsProcess}`, the function returns either `EmissionsProcess` if
the input yaml file includes the field `emissions_process` or a `EmissionsEnergy`.
"""
function create_single_emissionsdata(
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{EmissionsProcess},
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the emission data
    if "emissions_process" ∈ keys(nodedata)
        return EmissionsProcess(
            Dict{ResourceEmit,TimeProfile}(
                resource_dict(Dict(nodedata["emissions_process"]), 𝒫, 𝒯),
            ),
        )
    else
        return EmissionsEnergy()
    end
end

"""
When `datatype::Type{EmissionsEnergy}`, the function returns an `EmissionsEnergy`.
"""
function create_single_emissionsdata(
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{EmissionsEnergy},
    casetype,
)
    return EmissionsEnergy()
end
