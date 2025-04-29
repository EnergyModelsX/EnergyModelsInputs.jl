function INP.create_modeltype(
    type::Type{InvestmentModel},
    folder,
    𝒫,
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
