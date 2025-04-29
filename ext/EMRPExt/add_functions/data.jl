function INP.create_single_extradata(
    extra_data,
    casedata,
    nodedata,
    nodetype,
    modeltype::EnergyModel,
    datatype::Type{<:ScheduleConstraint},
    casetype,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)

    # Create the schedule constraints data
    schedule_data = ScheduleConstraint{SCHEDULE_MAP[nodedata["schedule_type"]]}(
        match_resource(nodedata["schedule_resource"], 𝒫),
        time_profile(nodedata["schedule_value"], 𝒯),
        time_profile(nodedata["schedule_flag"], 𝒯),
        time_profile(nodedata["schedule_penalty"], 𝒯),
    )
    push!(extra_data, schedule_data)
end
