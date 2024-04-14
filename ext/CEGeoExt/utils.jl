""" 
    product_tm(tm, products)

Return product of type `Resource` corresponding to the product name of a given `TransmissionMode`.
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
    to_area(area, areas)

Find and return the first instance of an `Area` with a given name in a list of `Area`s. 
"""
function to_area(area, areas)
    return areas[findfirst(x -> String(x.name) == area, areas)]
end

"""
    to_modes(mode, transmissionmodes)

Find and return the first instance of a `TransmissionMode` with a given name in a list of `TransmissionMode`s.
"""
function to_modes(mode, transmissionmodes)
    return transmissionmodes[findfirst(x -> String(x.id) == mode, transmissionmodes)]
end

"""
    init_dir(x)

The function handles the initialization of the direction (for example for `PipelineMode`),
specifically in the case where an unwanted format or null is given.
"""
function init_dir(x)
    return 1
end

function init_dir(x::Real)
    return x
end
