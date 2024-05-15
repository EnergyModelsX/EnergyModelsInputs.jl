
"""
    create_single_extradata(extra_data, node, nodetype, modeltype::EnergyModel, T, 𝒫, datatype)

The function is used to add the extra data of a node when using additional packages.
An example is ExtraInvData when using InvesmtneModels.jl. The function is redipatched
over for use with specific packages.
"""
function create_single_extradata(extra_data, nodedata, nodetype, modeltype::EnergyModel, T, 𝒫, datatype)
    return extra_data
end

"""
    create_single_extradata(extra_data, node, nodetype, modeltype::EnergyModel, T::TimeStructure, 𝒫, datatype::EmissionsData)

The function is used to add the extra data related to emissions and capture of process and energy-related emissions of a node.
"""
function create_single_extradata(
    extra_data,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    T::TimeStructure,
    𝒫,
    datatype::Type{EmissionsData},
)
    emdata_type = EMISSIONSDATA_MAP[nodedata["Type"]]
    emission_data = create_single_emissionsdata(nodedata, nodetype, modeltype, T, 𝒫, emdata_type)

    push!(
        extra_data,
        emission_data)

    return extra_data
end

"""
    create_single_emissionsdata(node, nodetype, modeltype::EnergyModel, T::TimeStructure, 𝒫, datatype::CaptureData)

The function is used to add the extra data related to capture of process and energy-related emissions of a node.
"""
function create_single_emissionsdata(
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    T::TimeStructure,
    𝒫,
    datatype::Type{<:CaptureData},
)

    return datatype(
            Dict{ResourceEmit, TimeProfile}(resource_dict(Dict(nodedata["Emissions"]), 𝒫, T)),
            nodedata["CO2 capture"]
        )
end

"""
    create_single_emissionsdata(node, nodetype, modeltype::EnergyModel, T::TimeStructure, 𝒫, datatype::CaptureEnergyEmissions)

The function is used to add the extra data related to capture of energy-related emissions of a node.
"""
function create_single_emissionsdata(
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    T::TimeStructure,
    𝒫,
    datatype::Type{CaptureEnergyEmissions},
)
    if "Emissions" in keys(nodedata)
        return CaptureEnergyEmissions(
            Dict{ResourceEmit, TimeProfile}(resource_dict(Dict(nodedata["Emissions"]), 𝒫, T)),
            nodedata["CO2 capture"])
    else
        return CaptureEnergyEmissions(
            nodedata["CO2 capture"])
    end
end

"""
    create_single_emissionsdata(node, nodetype, modeltype::EnergyModel, T::TimeStructure, 𝒫, datatype::EmissionsProcess)

The function is used to add the extra data related to process emissions of a node without capture.
"""
function create_single_emissionsdata(
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    T::TimeStructure,
    𝒫,
    datatype::Type{EmissionsProcess},
)
    if "Emissions" in keys(nodedata)
        return EmissionsProcess(
            Dict{ResourceEmit, TimeProfile}(resource_dict(Dict(nodedata["Emissions"]), 𝒫, T))
            )
    else
        return EmissionsEnergy()
    end
end

"""
create_single_emissionsdata(node, nodetype, modeltype::EnergyModel, T::TimeStructure, 𝒫, datatype::EmissionsEnergy)

The function is used to add the extra data related to energy-related emissions of a node without capture.
"""
function create_single_emissionsdata(
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    T::TimeStructure,
    𝒫,
    datatype::Type{EmissionsEnergy},
)

    return EmissionsEnergy()
end
