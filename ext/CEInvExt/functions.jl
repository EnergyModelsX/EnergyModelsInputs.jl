function CEM.create_modeltype_inst(type_of_model::Type{InvestmentModel}, data_dicts, 𝒫)
    CO2 = filter(x -> x.id == "CO2", 𝒫)[1]
    modeltype = InvestmentModel(
        data_dicts["emission_limit"],
        data_dicts["emission_price"],
        CO2,
        data_dicts["discount_rate"],
    )
    return modeltype
end
