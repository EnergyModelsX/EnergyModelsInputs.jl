"""
    EMInp.create_modeltype(
        type::Type{<:InvestmentModel},
        dir_src::String,
        dir_dest::String,
        𝒫::Vector{<:Resource},
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
    )

Creates and returns the [`InvestmentModel`](@extref EnergyModelsBase.InvestmentModel)
instance for the energy model.

# Arguments
- `type::Type{<:InvestmentModel}` is the type of the energy model that should be created.
- `dir_src::String` is the absolute path of the main directory.
- `dir_dest::String` is the directory where the YAML file is located.
- `𝒫::Vector{<:Resource}` is the vector of [`Resource`](@extref EnergyModelsBase.Resource)s
  used in the model.
- `𝒯::TimeStructure` is the chosen time structure for the model.
- `storyline::AbstractStoryline` is the storyline object.
"""
function EMInp.create_modeltype(
    type::Type{<:InvestmentModel},
    dir_src::String,
    dir_dest::String,
    𝒫::Vector{<:Resource},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    # Read the global data and create the modeltype
    data = YAML.load_file(joinpath(dir_dest, "global_data.yml"))
    co2_name = haskey(data, "co2_instance") ? data["co2_instance"] : "CO2"
    return InvestmentModel(
        resource_dict(Dict(data["emission_limit"]), 𝒫, 𝒯, dir_src),
        resource_dict(Dict(data["emission_price"]), 𝒫, 𝒯, dir_src),
        match_resource(co2_name, 𝒫),
        data["discount_rate"],
    )
end
