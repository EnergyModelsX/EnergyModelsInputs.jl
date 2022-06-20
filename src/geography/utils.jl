function product_tm(tm,products)
    product=nothing
    for p ∈ products
        if String(p.id) == tm.Resource
            product= p
        end
    end
    if isnothing(product)
        error("No product corresponding to $(tm.Resource) in products")
    end
    return product
end

function to_area(area,areas)
    return areas[findfirst(x-> String(x.Name) == area, areas)]
end

function to_modes(mode,transmissionmodes)
    return transmissionmodes[findfirst(x-> String(x.Name) == mode, transmissionmodes)]
end