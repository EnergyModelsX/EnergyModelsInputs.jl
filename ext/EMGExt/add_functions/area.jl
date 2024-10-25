"""
    create_single_area(
        areatype::Type{<:Area},
        casedata,
        area_name,
        area_id,
        area_data,
        an,
        storyline::INP.AbstractStoryline,
        modeltype::EnergyModel,
        casetype,
    )

Returns a single area of the given `areatype` with the data provided in area_data. The f
unction can be redispatched for specific storylines or cases.

# Arguments
- `areatype::Type{Area}` is the type of the area.
- `casedata` is the case data. It is necessary to include it to extract the used time structure.
- `area_name` is the name of the area.
- `area_id` is the id of the area.
- `area_data` is the dictionary with the specific information of the area.
- `an` is the availability node of the area.
- `storyline` is the used storyline. It is not used in default, but can be used for changing
   all instances of a transmission mode type within a `Storyline`. In this case, it is
   necessary to create a new method.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.
- `casetype` is the case type. It is currently not used.

It is implemented for the default types of `EnergyModelsGeography`, that is:
- `Area` and
- `LimitedExchangeArea`.
"""
function create_single_area(
    areatype::Type{<:Area},
    casedata,
    area_id,
    area_name,
    area_data,
    an,
    storyline::INP.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    return RefArea(area_id, area_name, area_data["longitude"], area_data["latitude"], an)
end

function create_single_area(
    areatype::Type{LimitedExchangeArea},
    casedata,
    area_id,
    area_name,
    area_data,
    an,
    storyline::INP.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    return LimitedExchangeArea(
        area_id,
        area_name,
        area_data["longitude"],
        area_data["latitude"],
        an,
        resource_dict(
            Dict(area_data["exchange_limit"]),
            INP.products(casedata),
            INP.time_structure(casedata),
        ),
    )
end
