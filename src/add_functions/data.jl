
"""
    create_single_extradata(extra_data, casedata, nodedata, nodetype, modeltype::EnergyModel, datatype, casetype)

The function is used to add the extra data of a node when using additional packages.
An example is ExtraInvData when using InvesmtneModels.jl. The function is redipatched
over for use with specific packages.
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
    create_single_extradata(extra_data, casedata, nodedata, nodetype, modeltype::EnergyModel, datatype::EmissionsData, casetype)

The function is used to add the extra data related to emissions and capture of process and energy-related emissions of a node.
"""
function create_single_extradata(
    extra_data,
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{EmissionsData},
    casetype,
)
    emdata_type = EMISSIONSDATA_MAP[nodedata["emissions_type"]]
    emission_data = create_single_emissionsdata(
        casedata,
        nodedata,
        nodetype,
        modeltype,
        emdata_type,
        casedata.case,
    )

    push!(extra_data, emission_data)

    return extra_data
end

"""
    create_single_emissionsdata(nodedata, nodetype, modeltype::EnergyModel, datatype::CaptureData, casedata, casetype)

The function is used to add the extra data related to capture of process and energy-related emissions of a node.
"""
function create_single_emissionsdata(
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{<:CaptureData},
    casetype,
)
    return datatype(
        Dict{ResourceEmit,TimeProfile}(
            resource_dict(
                Dict(nodedata["emissions_process"]),
                products(casedata),
                time_structure(casedata),
            ),
        ),
        nodedata["emissions_CO2_capture"],
    )
end

"""
    create_single_emissionsdata(nodedata, nodetype, modeltype::EnergyModel, datatype::CaptureEnergyEmissions, casedata, casetype)

The function is used to add the extra data related to capture of energy-related emissions of a node.
"""
function create_single_emissionsdata(
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{CaptureEnergyEmissions},
    casetype,
)
    if "emissions_process" ∈ keys(nodedata)
        return CaptureEnergyEmissions(
            Dict{ResourceEmit,TimeProfile}(
                resource_dict(
                    Dict(nodedata["emissions_process"]),
                    products(casedata),
                    time_structure(casedata),
                ),
            ),
            nodedata["emissions_CO2_capture"],
        )
    else
        return CaptureEnergyEmissions(nodedata["emissions_CO2_capture"])
    end
end

"""
    create_single_emissionsdata(nodedata, nodetype, modeltype::EnergyModel, datatype::EmissionsProcess, casedata, casetype)

The function is used to add the extra data related to process emissions of a node without capture.
"""
function create_single_emissionsdata(
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{EmissionsProcess},
    casetype,
)
    if "emissions_process" ∈ keys(nodedata)
        return EmissionsProcess(
            Dict{ResourceEmit,TimeProfile}(
                resource_dict(
                    Dict(nodedata["emissions_process"]),
                    products(casedata),
                    time_structure(casedata),
                ),
            ),
        )
    else
        return EmissionsEnergy()
    end
end

"""
create_single_emissionsdata(nodedata, nodetype, modeltype::EnergyModel, datatype::EmissionsEnergy, casedata, casetype)

The function is used to add the extra data related to energy-related emissions of a node without capture.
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
