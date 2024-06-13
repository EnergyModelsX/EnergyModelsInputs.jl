"""
    create_single_area(
        areatype::Type{Area},
        casedata,
        area_name,
        area_data,
        i,
        an,
        storyline::CEM.AbstractStoryline,
        modeltype::EnergyModel,
        casetype,
    )

Create a single `RefArea` object.

# Arguments
- `areatype::Type{Area}`: The type of the area.
- `casedata`: The case data.
- `area_name`: The name of the area.
- `area_data`: The data for the area.
- `i`: The id or name of the area.
- `an`: The availability node for the area.
- `storyline::CEM.AbstractStoryline`: The storyline object.
- `modeltype::EnergyModel`: The type of the model.
- `casetype`: The type of the case object.

# Returns
- A `RefArea` object with the specified properties.
"""
function create_single_area(
    areatype::Type{RefArea},
    casedata,
    area_name,
    area_data,
    i,
    an,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    return RefArea(i, area_name, area_data["lon"], area_data["lat"], an)
end

function create_single_area(
    areatype::Type{LimitedExchangeArea},
    casedata,
    area_name,
    area_data,
    i,
    an,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    return LimitedExchangeArea(
        i,
        area_name,
        area_data["lon"],
        area_data["lat"],
        an,
        resource_dict(
            Dict(area_data["exchange_limit"]),
            CEM.products(casedata),
            CEM.time_structure(casedata),
        ),
    )
end
