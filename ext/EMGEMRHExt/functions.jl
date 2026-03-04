function EMInp.create_case(casedata::CaseData{EMGExt.FVGeoCaseDesc}, modeltype::EnergyModel)
    # Create (or extract) the individual entries for the `Case` type
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)
    𝒜, 𝒩, ℒ = EMGExt.create_areas_nodes_links(casedata, modeltype)
    ℒᵗʳᵃⁿˢ = EMGExt.create_transmissions(casedata, 𝒜, modeltype)
    𝒱, 𝒱_𝒳 = EMRHExt.create_future_values(𝒩, casedata, case_desc(casedata), modeltype)

    # Identify the required couplings
    couplings = vcat([[get_nodes, get_links], [get_areas, get_transmissions]], 𝒱_𝒳)

    return Case(𝒯, 𝒫, [𝒩, ℒ, 𝒜, ℒᵗʳᵃⁿˢ, 𝒱], couplings)
end
