"""
    get_fv_elements(id, fv_data::Dict, 𝒳ᵛᵉᶜ::Vector{Vector})

Returns the supertype of the elements of the future value `id` and the vector of these
elements in the element vectors `𝒳ᵛᵉᶜ`. The supertype is registered in `ELEMENT_MAP` for
the string of the key `element` of the future value data `fv_data` (default `Node`).

!!! warning "Errors"
    The function throws an `ArgumentError` if
    - the string of the key `element` is not registered in `ELEMENT_MAP` or
    - the element vectors `𝒳ᵛᵉᶜ` do not include elements of the supertype. Future values
      only receive the elements of element descriptions with a lower
      [`element_order`](@ref EnergyModelsInputs.element_order).
"""
function get_fv_elements(id, fv_data::Dict, 𝒳ᵛᵉᶜ::Vector{Vector})
    el_str = get(fv_data, "element", "Node")
    el_type = EMInp.map_type(EMInp.ELEMENT_MAP, el_str, "element")
    𝒳ˢᵘᵇ = filter(𝒳 -> isa(𝒳, Vector{<:el_type}), 𝒳ᵛᵉᶜ)
    isempty(𝒳ˢᵘᵇ) && throw(
        ArgumentError(
            "The future value `$(id)` uses the element `$(el_str)`, but the case does " *
            "not include elements of the type `$(el_str)`.",
        ),
    )
    return el_type, first(𝒳ˢᵘᵇ)
end
