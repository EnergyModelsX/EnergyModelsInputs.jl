function INP.create_single_data(
    data_type::Type{<:ScheduleConstraint},
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the schedule constraints data
    return ScheduleConstraint{SCHEDULE_MAP[element_data["schedule_type"]]}(
        match_resource(element_data["schedule_resource"], 𝒫),
        time_profile(element_data["schedule_value"], 𝒯, dir_data),
        time_profile(element_data["schedule_flag"], 𝒯, dir_data),
        time_profile(element_data["schedule_penalty"], 𝒯, dir_data),
    )
end
