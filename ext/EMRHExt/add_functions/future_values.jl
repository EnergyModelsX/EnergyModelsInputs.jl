"""
    create_future_values(
        𝒩::Vector{<:EMB.Node},
        casedata::AbstractCaseData,
        casedesc::Union{AbstractCaseDesc,AbstractElementDesc},
        modeltype::EnergyModel,
    )

Returns a `Vector{FutureValue}` consisting of all future values types in the specified
`case` file.
"""
function create_future_values(
    𝒩::Vector{<:EMB.Node},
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
            𝒩,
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
        𝒩::Vector{<:EMB.Node},
        case_data::AbstractCaseData,
        storyline::AbstractStoryline,
        modeltype::EnergyModel,
    )

Returns a single future value of the given `fv_type` with the data provided in `fv_data`.
The function can be redispatched for specific storylines or cases.

# Arguments
- `fv_type::Type{...}` is the corresponding future value type. If you specify a new future
  value, you have to change the dispatch to, *e.g.*, `Type{TypeFutureValue}` for a
  `TypeFutureValue` future value.
- `id` is the name/id of the future value type.
- `fv_data::Dict` is the dictionary with the specific information of the future value.
- `𝒩::Vector{<:EMB.Node}` is the vector of `Node`s in the case study.
- `case_data::AbstractCaseData` is the case data. It is necessary to include it to extract
  the used time structure and resources.
- `storyline::AbstractStoryline` is the used storyline. It is not used in default, but can
  be used for changing all instances of a future value type within a `Storyline`. In this case, it
  is necessary to create a new method.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.

It is implemented for the default types of `EnergyModelsRecedingHorizon`, that is:
- [`TypeFutureValue`](@extref EnergyModelsRecedingHorizon.TypeFutureValue) and
- [`StorageValueCuts`](@extref EnergyModelsRecedingHorizon.StorageValueCuts).

If you have created a new future value description, it is necessary that you add a method to
this function.
"""
function create_single_future_value(
    fv_type::Type{TypeFutureValue},
    id,
    fv_data::Dict,
    𝒩::Vector{<:EMB.Node},
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Identify the chosen element type
    el_map = EMInp.ELEMENT_MAP[get(fv_data, "element", "Node")]

    # Create the future value and the corresponding coupling
    return TypeFutureValue(
        el_map[fv_data["element_type"]],
        Dict(Symbol(k) => v for (k, v) ∈ fv_data["future_value"]),
    ), [[get_future_value, get_nodes]]
end

function create_single_future_value(
    fv_type::Type{StorageValueCuts},
    id,
    fv_data::Dict,
    𝒩::Vector{<:EMB.Node},
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Create the cuts
    cuts = create_stor_val_cuts(fv_data["cuts"], fv_data, 𝒩, case_data)

    # Create the future value and the corresponding coupling
    return StorageValueCuts(
        id,
        fv_data["time"],
        fv_data["weight"],
        haskey(fv_data, "time_weight") ? fv_data["time_weight"] : 1,
        cuts,
    ), [[get_future_value]]
end

function create_stor_val_cuts(
    cuts_data::Vector,
    fv_data::Dict,
    𝒩::Vector{<:EMB.Node},
    case_data::AbstractCaseData,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    dir_data = data_path(case_data)

    # Identify the chosen element type
    el_map = EMInp.ELEMENT_FUN_MAP[get(fv_data, "element", "Node")]

    # Define the coefficients
    cuts = StorageValueCut[]
    for (id, val) ∈ enumerate(cuts_data)
        coeffs = [
            ElementValue(
                el_map(n, 𝒩),
                isa(v, Number) ? v : time_profile(v, 𝒯, dir_data),
            )
        for (n, v) ∈ val["coefficients"]]
        push!(cuts, StorageValueCut(id, coeffs, val["bound"]))
    end
    return cuts
end

function create_stor_val_cuts(
    cuts_data::Dict,
    fv_data::Dict,
    𝒩::Vector{<:EMB.Node},
    case_data::AbstractCaseData,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    dir_data = data_path(case_data)

    # Identify the chosen element type
    el_map = EMInp.ELEMENT_FUN_MAP[get(fv_data, "element", "Node")]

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
            push!(coeffs, ElementValue(el_map(String(n.element), 𝒩), value))
        end
        push!(cuts, StorageValueCut(cut.cut, coeffs, cut.value))
    end
    return cuts
end
