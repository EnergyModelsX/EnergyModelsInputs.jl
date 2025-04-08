
function INP.create_single_resource(
    resourcetype::Type{ResourceHeat},
    res,
    id,
    T,
    storyline::AbstractStoryline,
    casetype,
)
    tmp = resourcetype(
        id,
        res["temperature_supply"],
        res["temperature_return"],
    )

    return tmp
end
