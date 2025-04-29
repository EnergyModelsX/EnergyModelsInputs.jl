function INP.create_single_resource(
    resourcetype::Type{ResourceHeat},
    res,
    id,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    casetype,
)
    return resourcetype(
        id,
        res["temperature_supply"],
        res["temperature_return"],
    )
end
