function INP.create_single_emissionsdata(
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{CaptureFlueGas},
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    if "emissions_process" ∈ keys(nodedata)
        tmp = CaptureFlueGas(
            Dict{ResourceEmit,TimeProfile}(
                resource_dict(Dict(nodedata["emissions_process"]), 𝒫, 𝒯),
            ),
            nodedata["emissions_CO2_capture"],
        )
    else
        tmp = CaptureFlueGas(nodedata["emissions_CO2_capture"])
    end
    return tmp
end
