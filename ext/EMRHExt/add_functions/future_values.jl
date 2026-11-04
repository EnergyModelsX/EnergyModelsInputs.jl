"""
    create_future_values(
        𝒳ᵛᵉᶜ::Vector{Vector},
        casedata::AbstractCaseData,
        casedesc::Union{AbstractCaseDesc,AbstractElementDesc},
        modeltype::EnergyModel,
    )

Returns a `Vector{FutureValue}` consisting of all future values types in the specified
`case` file and the corresponding couplings. The future values can be assigned to the
elements of the already created element vectors `𝒳ᵛᵉᶜ`.
"""
function create_future_values(
    𝒳ᵛᵉᶜ::Vector{Vector},
    casedata::AbstractCaseData,
    casedesc::Union{AbstractCaseDesc,AbstractElementDesc},
    modeltype::EnergyModel,
)
    # Instantiate the vector
    𝒱 = FutureValue[]
    𝒱_𝒳 = Vector{Vector{Function}}[]

    # Create all specified future values
    for (id, fv_data) ∈ get_future_value(casedesc)
        v, v_x = create_single_future_value(
            EMInp.map_type(FUTURE_VALUE_MAP, fv_data, "type"),
            id,
            fv_data,
            𝒳ᵛᵉᶜ,
            casedata,
            EMInp.storyline(casedata),
            modeltype,
        )
        push!(𝒱, v)
        𝒱_𝒳 = vcat(𝒱_𝒳, v_x)

    end
    return 𝒱, convert(Vector{Vector{Function}}, unique(𝒱_𝒳))
end

"""
    create_single_future_value(
        fv_type::Type{...},
        id,
        fv_data::Dict,
        𝒳ᵛᵉᶜ::Vector{Vector},
        case_data::AbstractCaseData,
        storyline::AbstractStoryline,
        modeltype::EnergyModel,
    )

Returns a single future value of the given `fv_type` with the data provided in `fv_data`
and the corresponding couplings. The function can be redispatched for specific storylines
or cases.

# Arguments
- `fv_type::Type{...}` is the corresponding future value type. If you specify a new future
  value, you have to change the dispatch to, *e.g.*, `Type{TypeFutureValue}` for a
  `TypeFutureValue` future value.
- `id` is the name/id of the future value type.
- `fv_data::Dict` is the dictionary with the specific information of the future value.
- `𝒳ᵛᵉᶜ::Vector{Vector}` is the vector of all element vectors created so far. The
  elements of the future value can be extracted through [`get_fv_elements`](@ref).
- `case_data::AbstractCaseData` is the case data. It is necessary to include it to extract
  the used time structure and resources.
- `storyline::AbstractStoryline` is the used storyline. It is not used in default, but can
  be used for changing all instances of a future value type within a `Storyline`. In this case, it
  is necessary to create a new method.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.

It is implemented for the default types of `EnergyModelsRecedingHorizon`, that is:
- [`TypeFutureValue`](@extref EnergyModelsRecedingHorizon.TypeFutureValue) with the
  coupling to the elements given by the key `element` and
- [`StorageValueCuts`](@extref EnergyModelsRecedingHorizon.StorageValueCuts) without a
  coupling to other elements.

If you have created a new future value description, it is necessary that you add a method to
this function.

!!! warning "Errors"
    The methods for `TypeFutureValue` and `StorageValueCuts` throw an `ArgumentError` if
    the key `element` is not `Node`, as `EnergyModelsRecedingHorizon` only supports nodes
    for these types. The method for `StorageValueCuts` throws in addition an
    `ArgumentError` if the coefficients of the cuts include nodes that are not `Storage`
    nodes.
"""
function create_single_future_value(
    fv_type::Type{TypeFutureValue},
    id,
    fv_data::Dict,
    𝒳ᵛᵉᶜ::Vector{Vector},
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Identify the chosen element type
    el_type, _ = get_fv_elements(id, fv_data, 𝒳ᵛᵉᶜ)
    el_type <: EMB.Node || throw(
        ArgumentError(
            "The future value `$(id)` of the type `TypeFutureValue` uses the element " *
            "`$(nameof(el_type))`. `EnergyModelsRecedingHorizon` only supports future " *
            "values of this type for nodes.",
        ),
    )
    el_map = EMInp.element_type_map(el_type)

    # Create the future value and the corresponding coupling
    return TypeFutureValue(
        EMInp.map_type(el_map, fv_data, "element_type"),
        Dict(Symbol(k) => v for (k, v) ∈ fv_data["future_value"]),
    ), [[get_future_value, EMInp.element_accessor(el_type)]]
end

function create_single_future_value(
    fv_type::Type{StorageValueCuts},
    id,
    fv_data::Dict,
    𝒳ᵛᵉᶜ::Vector{Vector},
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Identify the nodes and create the cuts
    el_type, 𝒩 = get_fv_elements(id, fv_data, 𝒳ᵛᵉᶜ)
    el_type <: EMB.Node || throw(
        ArgumentError(
            "The future value `$(id)` of the type `StorageValueCuts` uses the element " *
            "`$(nameof(el_type))`. Storage value cuts are only defined for storage nodes.",
        ),
    )
    cuts = create_stor_val_cuts(fv_data["cuts"], 𝒩, case_data)

    # Check that the coefficients of the cuts only include storage nodes
    𝒩ⁿᵒⁿ = unique([
        n for cut ∈ cuts for (n, _) ∈ EMRH.coefficients(cut) if !isa(n, Storage)
    ])
    isempty(𝒩ⁿᵒⁿ) || throw(
        ArgumentError(
            "The storage value cuts `$(id)` include coefficients of the nodes " *
            "`$(join([n.id for n ∈ 𝒩ⁿᵒⁿ], "`, `"))`, which are not storage nodes.",
        ),
    )

    # Create the future value and the corresponding coupling
    return StorageValueCuts(
        id,
        fv_data["time"],
        fv_data["weight"],
        haskey(fv_data, "time_weight") ? fv_data["time_weight"] : 1,
        cuts,
    ), [[get_future_value]]
end

"""
    create_stor_val_cuts(cuts_data::Vector, 𝒩::Vector{<:EMB.Node}, case_data::AbstractCaseData)
    create_stor_val_cuts(cuts_data::Dict, 𝒩::Vector{<:EMB.Node}, case_data::AbstractCaseData)

Returns the vector of
[`StorageValueCut`](@extref EnergyModelsRecedingHorizon.StorageValueCut)s of a
[`StorageValueCuts`](@extref EnergyModelsRecedingHorizon.StorageValueCuts) future value.

The cuts are provided either as a vector with the keys `coefficients` and `bound` for each
cut or as a dictionary with the paths to the CSV files of the coefficients and the bounds
(keys `coefficients` and `bounds`). The elements of the coefficients are identified through
[`match_node`](@ref EnergyModelsInputs.match_node).

## Arguments
- `cuts_data` is the data of the cuts, a vector of cuts or a dictionary with the paths to
  the CSV files.
- `𝒩::Vector{<:EMB.Node}` is the vector of `Node`s in the case study.
- `case_data::AbstractCaseData` is the case data. It is necessary to include it to extract
  the used time structure and the path of the data.
"""
function create_stor_val_cuts(
    cuts_data::Vector,
    𝒩::Vector{<:EMB.Node},
    case_data::AbstractCaseData,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    dir_data = data_path(case_data)

    # Define the coefficients
    cuts = StorageValueCut[]
    for (id, val) ∈ enumerate(cuts_data)
        coeffs = [
            ElementValue(
                EMInp.match_node(n, 𝒩),
                isa(v, Number) ? v : time_profile(v, 𝒯, dir_data),
            )
        for (n, v) ∈ val["coefficients"]]
        push!(cuts, StorageValueCut(id, coeffs, val["bound"]))
    end
    return cuts
end

function create_stor_val_cuts(
    cuts_data::Dict,
    𝒩::Vector{<:EMB.Node},
    case_data::AbstractCaseData,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    dir_data = data_path(case_data)

    # Read the respective data frames for bounds and coefficients
    df_coeffs = CSV.read(
        joinpath(dir_data, normpath(cuts_data["coefficients"])), DataFrame, comment="#"
    )
    df_bounds = CSV.read(
        joinpath(dir_data, normpath(cuts_data["bounds"])), DataFrame, comment="#"
    )
    # Define the coefficients
    cuts = StorageValueCut[]
    for cut ∈ eachrow(df_bounds)
        coeffs = ElementValue[]
        for n ∈ eachrow(filter(r -> r.cut == cut.cut, df_coeffs))
            if isa(n.value, Number)
                value = n.value
            else
                # A column with a path is read as strings, including the numbers
                num = tryparse(Float64, n.value)
                value = isnothing(num) ? time_profile(String(n.value), 𝒯, dir_data) : num
            end
            push!(coeffs, ElementValue(EMInp.match_node(String(n.element), 𝒩), value))
        end
        push!(cuts, StorageValueCut(cut.cut, coeffs, cut.value))
    end
    return cuts
end
