function EMInp.create_modeltype(
    type::Type{RecHorOperationalModel},
    dir_data::String,
    dir_dest::String,
    𝒫::Vector{<:Resource},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    # Read the global data and create the modeltype
    data = YAML.load_file(joinpath(dir_dest, "global_data.yml"))
    co2_name = haskey(data, "co2_instance") ? data["co2_instance"] : "CO2"
    return RecHorOperationalModel(
        resource_dict(Dict(data["emission_limit"]), 𝒫, 𝒯, dir_data),
        resource_dict(Dict(data["emission_price"]), 𝒫, 𝒯, dir_data),
        match_resource(co2_name, 𝒫),
    )
end

"""
    EMInp.create_case(casedata::CaseData{<:FVCaseDesc}, modeltype::EnergyModel)

Returns an instance of [`Case`](@extref EnergyModelsBase.Case) which can be used for a model
in `EnergyModelsX`.

The default approach creates a standard `EnergyModelsBase` case type, that is with `Node`s
and `Link`s, extended with `FutureValue`s. The function can be extended through the model
type.
"""
function EMInp.create_case(casedata::CaseData{<:FVCaseDesc}, modeltype::EnergyModel)
    # Create (or extract) the individual entries for the `Case` type
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)
    𝒩, ℒ = EMInp.create_node_links("", casedata, modeltype)
    𝒱, 𝒱_𝒳 = create_future_values(𝒩, casedata, case_desc(casedata), modeltype)

    # Identify the required couplings
    couplings = vcat([[get_nodes, get_links]], 𝒱_𝒳)

    return Case(𝒯, 𝒫, [𝒩, ℒ, 𝒱], couplings)
end

"""
    EMInp.create_input_files(
        case::Case,
        modeltype::RecHorOperationalModel,
        folder::String;
        kwargs...,
    )

Writing input files is not implemented for a `RecHorOperationalModel` and throws an
`ArgumentError`.
"""
function EMInp.create_input_files(
    case::Case,
    modeltype::RecHorOperationalModel,
    folder::String;
    kwargs...,
)
    throw(
        ArgumentError(
            "Writing input files is not implemented for the model type " *
            "`RecHorOperationalModel`.",
        ),
    )
end
