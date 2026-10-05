"""
    create_single_transmission_mode(
        mode_type::Type{<:TransmissionMode},
        id,
        mode_data::Dict,
        dist_fact::Real,
        case_data::CaseData{<:AbstractGeoCaseDesc},
        storyline::EMInp.AbstractStoryline,
        modeltype::EnergyModel,
    )

Returns a single transmission mode of the given `mode_type` with the data provided in `mode_data`.
The function can be redispatched for specific storylines or cases.

# Arguments
- `mode_type::Type{...}` is the corresponding transmission mode type. If you specify a new
  transmission mode, you have to change the dispatch to, *e.g.*, `Type{PipeSimple}` for a
  `PipeSimple` transmission mode.
- `id` is the name/id of the transmission mode.
- `mode_data::Dict` is the dictionary with the specific information of the transmission mode.
- `dist_fact::Real` is the distance factor. It is currently not used, but can be utilized by
  the user for novel `TransmissionMode`s.
- `case_data::CaseData{<:AbstractGeoCaseDesc}` is the case data. It is necessary to include
  it to extract the used time structure and resources.
- `storyline::AbstractStoryline` is the used storyline. It is not used in default, but can
  be used for changing all instances of a node type within a `Storyline`. In this case, it
  is necessary to create a new method.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.


It is implemented for the default types of `EnergyModelsGeography`, that is:
- `RefStatic`,
- `RefDynamic`,
- `PipeSimple`, and
- `PipeLinepackSimple`.

If you have created a new transmission mode description, it is necessary that you add a method
to this function.
"""
function create_single_transmission_mode(
    mode_type::Type{RefStatic},
    id,
    mode_data::Dict,
    dist_fact::Real,
    case_data::CaseData{<:AbstractGeoCaseDesc},
    storyline::EMInp.AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the transmission mode
    return RefStatic(
        id,
        match_resource(mode_data["resource"], 𝒫),
        time_profile(mode_data["capacity"], 𝒯, dir_data),
        time_profile(mode_data["loss"], 𝒯, dir_data),
        time_profile(mode_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(mode_data["OPEX_fixed"], 𝒯, dir_data),
        mode_data["directions"],
        create_data(mode_type, mode_data, case_data, modeltype),
    )
end
function create_single_transmission_mode(
    mode_type::Type{RefDynamic},
    id,
    mode_data::Dict,
    dist_fact::Real,
    case_data::CaseData{<:AbstractGeoCaseDesc},
    storyline::EMInp.AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the transmission mode
    return RefDynamic(
        id,
        match_resource(mode_data["resource"], 𝒫),
        time_profile(mode_data["capacity"], 𝒯, dir_data),
        time_profile(mode_data["loss"], 𝒯, dir_data),
        time_profile(mode_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(mode_data["OPEX_fixed"], 𝒯, dir_data),
        mode_data["directions"],
        create_data(mode_type, mode_data, case_data, modeltype),
    )
end
function create_single_transmission_mode(
    mode_type::Type{PipeSimple},
    id,
    mode_data::Dict,
    dist_fact::Real,
    case_data::CaseData{<:AbstractGeoCaseDesc},
    storyline::EMInp.AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the transmission mode
    return PipeSimple(
        id,
        match_resource(mode_data["inlet"], 𝒫),
        match_resource(mode_data["outlet"], 𝒫),
        match_resource(mode_data["consuming"], 𝒫),
        time_profile(mode_data["consumption_rate"], 𝒯, dir_data),
        time_profile(mode_data["capacity"], 𝒯, dir_data),
        time_profile(mode_data["loss"], 𝒯, dir_data),
        time_profile(mode_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(mode_data["OPEX_fixed"], 𝒯, dir_data),
        create_data(mode_type, mode_data, case_data, modeltype),
    )
end
function create_single_transmission_mode(
    mode_type::Type{PipeLinepackSimple},
    id,
    mode_data::Dict,
    dist_fact::Real,
    case_data::CaseData{<:AbstractGeoCaseDesc},
    storyline::EMInp.AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the transmission mode
    return PipeLinepackSimple(
        id,
        match_resource(mode_data["inlet"], 𝒫),
        match_resource(mode_data["outlet"], 𝒫),
        match_resource(mode_data["consuming"], 𝒫),
        time_profile(mode_data["consumption_rate"], 𝒯, dir_data),
        time_profile(mode_data["capacity"], 𝒯, dir_data),
        time_profile(mode_data["loss"], 𝒯, dir_data),
        time_profile(mode_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(mode_data["OPEX_fixed"], 𝒯, dir_data),
        mode_data["energy_share"],
        create_data(mode_type, mode_data, case_data, modeltype),
    )
end

"""
    get_inlet_resources(mode_type::Type{<:TransmissionMode}, mode_data::Dict, 𝒫::Vector{<:Resource})
    get_inlet_resources(mode_type::Type{<:PipeMode}, mode_data::Dict, 𝒫::Vector{<:Resource})

Returns the inlet resources of the transmission mode specified with the given `mode_type`
and resources `𝒫`.

!!! tip "New `TransmissionMode`s"
    If you create a new `TransmissionMode` with different names for specifying the resources,
    that is `resource` for all subtypes of `TransmissionMode` and both `inlet` and `consuming`
    for all subtypes of `PipeMode`, you must create a new method for this function.
"""
function get_inlet_resources(
    mode_type::Type{<:TransmissionMode},
    mode_data::Dict,
    𝒫::Vector{<:Resource},
)
    return Resource[match_resource(mode_data["resource"], 𝒫)]
end
function get_inlet_resources(
    mode_type::Type{<:PipeMode},
    mode_data::Dict,
    𝒫::Vector{<:Resource},
)
    return Resource[
        match_resource(mode_data["inlet"], 𝒫),
        match_resource(mode_data["consuming"], 𝒫),
    ]
end

"""
    get_outlet_resources(mode_type::Type{<:TransmissionMode}, mode_data::Dict, 𝒫::Vector{<:Resource})
    get_outlet_resources(mode_type::Type{<:PipeMode}, mode_data::Dict, 𝒫::Vector{<:Resource})

Returns the outlet resources of the transmission mode specified with the given `mode_type`
and resources `𝒫`.

!!! tip "New `TransmissionMode`s"
    If you create a new `TransmissionMode` with different names for specifying the resources,
    that is `resource` for all subtypes of `TransmissionMode` and `outlet` for all subtypes
    of `PipeMode`, you must create a new method for this function.
"""
function get_outlet_resources(
    mode_type::Type{<:TransmissionMode},
    mode_data::Dict,
    𝒫::Vector{<:Resource},
)
    return Resource[match_resource(mode_data["resource"], 𝒫)]
end
function get_outlet_resources(
    mode_type::Type{<:PipeMode},
    mode_data::Dict,
    𝒫::Vector{<:Resource},
)
    return Resource[match_resource(mode_data["outlet"], 𝒫)]
end
