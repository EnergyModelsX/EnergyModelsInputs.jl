function EMInp.create_emission_data(
    datatype::Type{CaptureFlueGas},
    element_type,
    node_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    if "emissions_process" ∈ keys(node_data)
        tmp = CaptureFlueGas(
            Dict{ResourceEmit,TimeProfile}(
                resource_dict(Dict(node_data["emissions_process"]), 𝒫, 𝒯, dir_data),
            ),
            node_data["emissions_CO2_capture"],
        )
    else
        tmp = CaptureFlueGas(node_data["emissions_CO2_capture"])
    end
    return tmp
end
