function INP.create_single_extradata(
    extra_data,
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{<:ScheduleConstraint},
    casetype,
)
    # Extract specific data from the case
    𝒯 = INP.time_structure(casedata)
    𝒫 = INP.products(casedata)

    schedule_data = ScheduleConstraint{SCHEDULE_MAP[nodedata["schedule_type"]]}(
        resource_match(nodedata["schedule_resource"], 𝒫),
        time_profile(nodedata["schedule_value"], 𝒯),
        time_profile(nodedata["schedule_flag"], 𝒯),
        time_profile(nodedata["schedule_penalty"], 𝒯),
    )
    push!(extra_data, schedule_data)
end
