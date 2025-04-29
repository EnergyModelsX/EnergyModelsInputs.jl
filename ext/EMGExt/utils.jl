"""
    product_tm(resource, products)

Return product of type `Resource` corresponding to the product name of a given
`TransmissionMode`.
"""
function product_tm(resource, products)
    product = nothing
    for p ∈ products
        if String(p.id) == resource
            product = p
        end
    end
    if isnothing(product)
        error("No product corresponding to $(resource) in products")
    end
    return product
end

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
    get_distance_factor(tm_data, t_data, areas)

Calculate the distance factor based on the provided data.

# Arguments
- `tm_data`: the transmission mode datas, a dictionary containing the cost loss type and
  possibly the distance.
- `t_data`: the transmission data, a dictionary containing the 'from' and 'to' areas.
- `areas`: the areas, a collection of area objects with latitude and longitude properties.

# Returns
- `d`: The distance factor. This is 1 if the cost loss type is 'absolute' or the distance
  from `tm_data` if the cost loss type is 'relative'. If relative and the distance is not
  provided, it is the haversine distance between the 'from' and 'to' areas, rounded to
  4 decimal places.
"""
function get_distance_factor(tm_data, t_data, areas)
    earth_radius = 6372.8

    if !("cost_loss_type" ∈ keys(tm_data)) || tm_data["cost_loss_type"] == "absolute"
        d = 1
    elseif (tm_data["cost_loss_type"] == "relative") && ("distance" ∈ keys(tm_data))
        d = tm_data["distance"]
    else
        from_lat = match_area(t_data["from"], areas).lat
        from_lon = match_area(t_data["from"], areas).lon
        to_lat = match_area(t_data["to"], areas).lat
        to_lon = match_area(t_data["to"], areas).lon
        d = haversine((from_lat, from_lon), (to_lat, to_lon), earth_radius)
        d = round(d; digits = 4)
    end
    return d
end

"""
    update_CAPEX!(tm,d)

Update the value of CAPEX for a transmission mode based on the distance factor provided.
"""
function update_CAPEX!(tm, d)
    if "invest_capacity_CAPEX" ∈ keys(tm)
        tm["invest_capacity_CAPEX"] = d * tm["invest_capacity_CAPEX"]
    end
    return tm
end
