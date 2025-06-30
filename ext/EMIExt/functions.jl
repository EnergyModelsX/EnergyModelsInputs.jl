"""
    INP.create_modeltype(
        type::Type{InvestmentModel},
        folder::String,
        𝒫::Vector{<:Resource},
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
    )

Creates and returns the [`InvestmentModel`](@extref EnergyModelsBase.InvestmentModel)
instance for the energy model.

# Arguments
- `type::Type{InvestmentModel}` is the type of the energy model that should be created.
- `folder::String` is the directory where the YAML file is located.
- `𝒫::Vector{<:Resource}` is the vector of [`Resource`](@extref EnergyModelsBase.Resource)s
  used in the model.
- `𝒯::TimeStructure` is the chosen time structure for the model.
- `storyline::AbstractStoryline` is the storyline object.
"""
function INP.create_modeltype(
    type::Type{<:InvestmentModel},
    folder::String,
    𝒫::Vector{<:Resource},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    # Read the global data and create the modeltype
    data = YAML.load_file(joinpath(folder, "global_data.yml"))
    return InvestmentModel(
        resource_dict(Dict(data["emission_limit"]), 𝒫, 𝒯),
        resource_dict(Dict(data["emission_price"]), 𝒫, 𝒯),
        match_resource("CO2", 𝒫),
        data["discount_rate"],
    )
end
