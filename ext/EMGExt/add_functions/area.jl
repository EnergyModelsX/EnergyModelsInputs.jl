"""
    create_single_area(
        area_type::Type{<:Area},
        id,
        area_name,
        area_data::Dict,
        avail::Availability,
        case_data::AbstractCaseData,
        storyline::AbstractStoryline,
        modeltype::EnergyModel,
    )

Returns a single area of the given `area_type` with the data provided in `area_data`. The
function can be redispatched for specific storylines or cases.

# Arguments
- `area_type::Type{Area}` is the type of the area.
- `id` is the id of the area.
- `area_name` is the name of the area.
- `area_data` is the dictionary with the specific information of the area.
- `avail` is the availability node of the area.
- `case_data` is the case data. It is necessary to include it to extract the used time structure.
- `storyline` is the used storyline. It is not used in default, but can be used for changing
   all instances of a transmission mode type within a `Storyline`. In this case, it is
   necessary to create a new method.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.

It is implemented for the default types of `EnergyModelsGeography`, that is:
- `RefArea` and
- `LimitedExchangeArea`.
"""
function create_single_area(
    area_type::Type{<:Area},
    id,
    area_name,
    area_data::Dict,
    avail::Availability,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    return RefArea(id, area_name, area_data["longitude"], area_data["latitude"], avail)
end

function create_single_area(
    area_type::Type{LimitedExchangeArea},
    id,
    area_name,
    area_data::Dict,
    avail::Availability,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the area
    return LimitedExchangeArea(
        id,
        area_name,
        area_data["longitude"],
        area_data["latitude"],
        avail,
        resource_dict(Dict(area_data["exchange_limit"]), 𝒫, 𝒯, dir_data),
    )
end
