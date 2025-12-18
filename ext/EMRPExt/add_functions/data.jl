function EMInp.create_single_data(
    data_type::Type{EqualSchedule},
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
    return ScheduleConstraint{EqualSchedule}(
        match_resource(element_data["schedule_equal_resource"], 𝒫),
        time_profile(element_data["schedule_equal_value"], 𝒯, dir_data),
        time_profile(element_data["schedule_equal_flag"], 𝒯, dir_data),
        time_profile(element_data["schedule_equal_penalty"], 𝒯, dir_data),
    )
end
function EMInp.create_single_data(
    data_type::Type{MaxSchedule},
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
    return ScheduleConstraint{MaxSchedule}(
        match_resource(element_data["schedule_maximum_resource"], 𝒫),
        time_profile(element_data["schedule_maximum_value"], 𝒯, dir_data),
        time_profile(element_data["schedule_maximum_flag"], 𝒯, dir_data),
        time_profile(element_data["schedule_maximum_penalty"], 𝒯, dir_data),
    )
end
function EMInp.create_single_data(
    data_type::Type{MinSchedule},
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
    return ScheduleConstraint{MinSchedule}(
        match_resource(element_data["schedule_minimum_resource"], 𝒫),
        time_profile(element_data["schedule_minimum_value"], 𝒯, dir_data),
        time_profile(element_data["schedule_minimum_flag"], 𝒯, dir_data),
        time_profile(element_data["schedule_minimum_penalty"], 𝒯, dir_data),
    )
end
