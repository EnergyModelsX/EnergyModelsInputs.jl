"""
    match_area(area_id::String, areas::Vector{<:Area})

Find and return the first instance of an area with `area_id` in all areas `𝒜`.
"""
function match_area(area_id::String, 𝒜::Vector{<:Area})
    idx = findfirst(a -> String(a.name) == area_id || String(a.id) == area_id, 𝒜)
    isnothing(idx) && error(
        "The area string `$(area_id)` is used within a declaration for a transmission " *
        "corridor, but not defined in the case file. Please check that you do not " *
        "have a typo.",
    )
    return 𝒜[idx]
end

"""
    match_mode(mode_id::String, ℳ::Vector{<:TransmissionMode})

Find and return the first instance of a mode with `mode_id` in all modes `ℳ`.
"""
function match_mode(mode_id::String, ℳ::Vector{<:TransmissionMode})
    idx = findfirst(tm -> String(tm.id) == mode_id, ℳ)
    isnothing(idx) && error(
        "The mode string `$(mode_id)` is used within a declaration, but not defined " *
        "in the case file. Please check that you do not have a typo.",
    )
    return ℳ[idx]
end

"""
    EMInp.element_type_map(::Type{<:Area})

Returns the mapping `AREA_MAP` of the type strings to the area types.
"""
EMInp.element_type_map(::Type{<:Area}) = AREA_MAP

"""
    EMInp.element_accessor(::Type{<:Area})

Returns the function `get_areas` that extracts the areas from a `Case`.
"""
EMInp.element_accessor(::Type{<:Area}) = get_areas

"""
    EMInp._warn_type(::Type{GeoAvailability}, ::Type{GenAvailability}, ::Any)

Suppresses the warning for a `GeoAvailability` node created through the method of
[`create_single_node`](@ref EnergyModelsInputs.create_single_node) for `Availability`
nodes, as it has the same fields as a `GenAvailability`.
"""
EMInp._warn_type(::Type{GeoAvailability}, ::Type{GenAvailability}, ::Any) = nothing

"""
    haversine(area_from::Area, area_to::Area; radius::Real=6372.8)

Returns the haversine distance between the areas `area_from` and `area_to` on a sphere with
the given `radius` in km. The coordinates are taken from the fields `lat` and `lon` of the
areas, so that their order cannot be mixed up.
"""
function haversine(area_from::Area, area_to::Area; radius::Real=6372.8)
    φ_from, φ_to = deg2rad(area_from.lat), deg2rad(area_to.lat)
    Δφ = φ_to - φ_from
    Δλ = deg2rad(area_to.lon - area_from.lon)
    h = sin(Δφ / 2)^2 + cos(φ_from) * cos(φ_to) * sin(Δλ / 2)^2
    return 2 * radius * asin(min(√h, one(h)))
end

"""
    get_distance_factor(mode_data::Dict, dist::Float64)

Returns the distance factor for a given mode and distance.

The distance factor is 1 if the cost loss type is 'absolute' or the distance from
`mode_data` if the cost loss type is 'relative'. If relative and the distance is not
provided, it is the haversine distance between the 'from' and 'to' areas, rounded to
4 decimal places. Other cost loss types result in a warning.

# Arguments
- `mode_data::Dict` is the transmission mode data, a dictionary containing the cost loss
  type and possibly the distance.
- `dist::Float64` is the calculated distance based on the haversine.
"""
function get_distance_factor(mode_data::Dict, dist::Float64)
    cost_loss_type = get(mode_data, "cost_loss_type", "absolute")
    if cost_loss_type ∉ ["absolute", "relative"]
        @warn(
            "The field `cost_loss_type` of the transmission mode `$(mode_data["name"])` " *
            "has the unsupported value `$(cost_loss_type)`. The haversine distance is " *
            "hence used as distance factor.",
        )
    end

    if cost_loss_type == "absolute"
        dist_fact = 1
    elseif (cost_loss_type == "relative") && haskey(mode_data, "distance")
        dist_fact = mode_data["distance"]
    else
        dist_fact = dist
    end
    return dist_fact
end

"""
    update_values!(mode_data::Dict, dist_fact::Real)

Update the values of loss and CAPEX for a transmission mode based on the distance factor
provided.
"""
function update_values!(mode_data::Dict, dist_fact::Real)
    mode_data["loss"] *= dist_fact
    if haskey(mode_data, "invest_capacity_CAPEX")
        mode_data["invest_capacity_CAPEX"] *= dist_fact
        if haskey(mode_data, "invest_capacity_CAPEX_absolute")
            mode_data["invest_capacity_CAPEX"] =
                mode_data["invest_capacity_CAPEX"] .+
                mode_data["invest_capacity_CAPEX_absolute"]
        end
    end
    if haskey(mode_data, "invest_capacity_CAPEX_offset")
        mode_data["invest_capacity_CAPEX_offset"] *= dist_fact
        if haskey(mode_data, "invest_capacity_CAPEX_offset_absolute")
            mode_data["invest_capacity_CAPEX_offset"] =
                mode_data["invest_capacity_CAPEX_offset"] .+
                mode_data["invest_capacity_CAPEX_offset_absolute"]
        end
    end
end
