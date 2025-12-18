function EMInp.create_single_resource(
    resourcetype::Type{ResourceHeat},
    p_data::Dict,
    dir_data::String,
    id,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    case_type::AbstractInputCase,
)
    return resourcetype(
        id,
        time_profile(p_data["temperature_supply"], 𝒯, dir_data),
        time_profile(p_data["temperature_return"], 𝒯, dir_data),
    )
end
