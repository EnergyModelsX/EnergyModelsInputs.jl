"""
    match_area(area_id::String, areas::Vector{<:Area})

Find and return the first instance of am node with `area_id` in all areas `𝒜`.
"""
function match_area(area_id::String, 𝒜::Vector{<:Area})
    return 𝒜[findfirst(x -> String(x.name) == area_id || String(x.id) == area_id, 𝒜)]
end

"""
    match_mode(mode_id::String, ℳ::Vector{<:TransmissionMode})

Find and return the first instance of a mode with `mode_id` in all modes `ℳ`.
"""
function match_mode(mode_id::String, ℳ::Vector{<:TransmissionMode})
    return ℳ[findfirst(x -> String(x.id) == mode_id, ℳ)]
end

"""
    init_dir(x)
    init_dir(x::Real)

The function handles the initialization of the direction (for example for `PipelineMode`),
specifically in the case where an unwanted format or null is given.
"""
function init_dir(x)
    return 1
end

function init_dir(x::Real)
    return x
end

"""
    get_distance_factor(mode_data::Dict, dist::Float64)

Returns the distance factor for a given mode and distance.

The distance factor is is 1 if the cost loss type is 'absolute' or the distance from
`mode_data` if the cost loss type is 'relative'. If relative and the distance is not
provided, it is the haversine distance between the 'from' and 'to' areas, rounded to
4 decimal places.

# Arguments
- `mode_data::Dict` is the transmission mode data, a dictionary containing the cost loss
  type and possibly the distance.
- `dist::Float64` is the calculated distance based on the haversine.
"""
function get_distance_factor(mode_data::Dict, dist::Float64)
    if !haskey(mode_data, "cost_loss_type") || mode_data["cost_loss_type"] == "absolute"
        dist_fact = 1
    elseif (mode_data["cost_loss_type"] == "relative") && haskey(mode_data, "distance")
        dist_fact = mode_data["distance"]
    else
        dist_fact = dist
    end
    return dist_fact
end

"""
    update_values!(mode_data::Dict, dist_fact::Real)

Update the value of CAPEX for a transmission mode based on the distance factor provided.
"""
function update_values!(mode_data::Dict, dist_fact::Real)
    mode_data["loss"] *= dist_fact
    if haskey(mode_data, "invest_capacity_CAPEX")
        mode_data["invest_capacity_CAPEX"] *= dist_fact
    end
end
