""" 
    product_tm(tm,products)

    Return product of type EnergyModelsBase.Resource corresponding to the product name of a given transmission mode
"""
function product_tm(resource,products)
    product=nothing
    for p ∈ products
        if String(p.id) == resource
            product= p
        end
    end
    if isnothing(product)
        error("No product corresponding to $(resource) in products")
    end
    return product
end

"""
    to_area(area,areas)

    Find and return the first instance of an area with a given name in a list of areas of type Geography.Area. 
"""
function to_area(area,areas)
    return areas[findfirst(x-> String(x.Name) == area, areas)]
end

"""
    to_modes(mode,transmissionmodes)

    Find and return the first instance of a transmission mode with a given name in a list of transmission modes of type Geography.TransmissionMode. 
"""
function to_modes(mode,transmissionmodes)
    return transmissionmodes[findfirst(x-> String(x.Name) == mode, transmissionmodes)]
end

"""
    init_dir(x)

The function handles the initialization of the direction (for example for PipelineMode), specifically in the case where an unwanted format or null is given.
"""
function init_dir(x)
    return 1
end

function init_dir(x::Real)
    return x
end