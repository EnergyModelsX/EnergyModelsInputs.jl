function INP.create_single_link(
    link_type::Type{DHPipe},
    from::EMB.Node,
    to::EMB.Node,
    link_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)

    # Create the link_data
    return DHPipe(
        string(from.id, "-", to.id),
        from,
        to,
        time_profile(link_data["capacity"], 𝒯),
        link_data["pipeline_length"],
        link_data["pipeline_loss_factor"],
        time_profile(link_data["temperature_ground"], 𝒯),
        match_resource(link_data["heat_resource"], 𝒫),
        INP.LINK_MAP[link_data["formulation"]](),
        INP.create_extradatas(link_data, link_type, modeltype, case_data),
    )
end
