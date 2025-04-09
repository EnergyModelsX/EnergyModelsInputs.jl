function INP.create_single_link(
    from::EMB.Node,
    to::EMB.Node,
    linktype::Type{DHPipe},
    casedata,
    link,
    formulation,
    modeltype,
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = INP.time_structure(casedata)
    𝒫 = INP.products(casedata)

    # Create the link
    tmp = Link[DHPipe(
        string(from.id, "-", to.id),
        from,
        to,
        time_profile(link["capacity"], 𝒯),
        link["pipeline_length"],
        link["pipeline_loss_factor"],
        time_profile(link["temperature_ground"], 𝒯),
        resource_match(link["resource_heat"], 𝒫),
        formulation(),
        INP.create_extradatas(link, linktype, modeltype, casedata),
    )]

    return tmp
end
