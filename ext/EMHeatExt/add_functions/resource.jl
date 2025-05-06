function INP.create_single_resource(
    resourcetype::Type{ResourceHeat},
    p_data::Dict,
    id,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    case_type::AbstractInputCase,
)
    return resourcetype(
        id,
        p_data["temperature_supply"],
        p_data["temperature_return"],
    )
end
