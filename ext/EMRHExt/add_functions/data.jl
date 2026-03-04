function EMInp.create_single_data(
    data_type::Type{InitData},
    element_type,
    element_data::Dict,
    case_data::AbstractCaseData,
    modeltype::RecHorOperationalModel,
)
    return InitData(Dict(Symbol(k) => v for (k, v) ∈ element_data["initial_data_value"]))
end
