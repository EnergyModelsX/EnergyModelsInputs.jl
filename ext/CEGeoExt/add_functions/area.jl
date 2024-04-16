function create_single_area(
    areatype::Type{RefArea},
    modeltype::EnergyModel,
    area,
    T::TimeStructure,
    𝒫,
    i,
    storyline::CEM.AbstractStoryline,
    case,
    casedata,
    an,
)
    return RefArea(
        i,
        area,
        areas(casedata)[area]["Lon"],
        areas(casedata)[area]["Lat"],
        an,
    )
end

function create_single_area(
    areatype::Type{LimitedExchangeArea},
    modeltype::EnergyModel,
    area,
    T::TimeStructure,
    𝒫,
    i,
    storyline::CEM.AbstractStoryline,
    case,
    casedata,
    an,
)
    return LimitedExchangeArea(
        i,
        area,
        areas(casedata)[area]["Lon"],
        areas(casedata)[area]["Lat"],
        an,
        resource_dict(
            Dict(
                k => time_profile(v, T) for
                (k, v) ∈ pairs(areas(casedata)[area]["Exchange_limit"])
            ),
            𝒫,
        ),
    )
end
