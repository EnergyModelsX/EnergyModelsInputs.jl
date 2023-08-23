"""
    create_extra_data(node, nodetype, modeltype::InvestmentModels.InvestmentModel, T::TimeStructure)

The function is used to create the extra data of a node when using the InvestmentModels package.
"""
function create_extra_data(node, nodetype, modeltype::EnergyModelsInvestments.InvestmentModel, T::TimeStructure)
    #println(keys(node["Data"]),typeof(keys(node["Data"])))
    if "InvestmentData" ∈ keys(node["Data"])
        extra_data = [EnergyModelsInvestments.InvData(
                Capex_cap = timeprofile(input_shape(node["Data"]["InvestmentData"]["Capex_cap"]), T),
                Cap_max_inst = timeprofile(input_shape(node["Data"]["InvestmentData"]["Cap_max_inst"]), T),
                Cap_max_add = timeprofile(input_shape(node["Data"]["InvestmentData"]["Cap_max_add"]), T),
                Cap_min_add = timeprofile(input_shape(node["Data"]["InvestmentData"]["Cap_min_add"]), T),
                Inv_mode = inv_type(node["Data"]["InvestmentData"]["Inv_mode"]),
                Cap_start = init_capstart(node["Data"]["InvestmentData"]["Cap_start"]),
                Cap_increment = timeprofile(input_shape(init_capincrement(node["Data"]["InvestmentData"]["Cap_increment"])), T),
                Life_mode = lifemode(node["Data"]["InvestmentData"]["Life_mode"]),
                Lifetime = timeprofile(input_shape(node["Data"]["InvestmentData"]["Lifetime"]), T),
            )
        ]
    else
        extra_data = [EnergyModelsBase.EmptyData()]
    end
    
    return extra_data
end

"""
    create_extra_data_stor(node, nodetype, modeltype::InvestmentModels.InvestmentModel, T::TimeStructure)

The function is used to create the extra data of a storage node when using the InvestmentModels package.
"""
function create_extra_data_stor(node, nodetype, modeltype::EnergyModelsInvestments.InvestmentModel, T::TimeStructure)
    if "InvestmentDataStorage" ∈ keys(node["Data"])
        extra_data = [EnergyModelsInvestments.InvDataStorage(
                Capex_rate = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Capex_rate"]), T),
                Rate_max_inst = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Rate_max_inst"]), T),
                Rate_max_add = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Rate_max_add"]), T),
                Rate_min_add = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Rate_min_add"]), T),
                Capex_stor = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Capex_stor"]), T),
                Stor_max_inst = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Stor_max_inst"]), T),
                Stor_max_add = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Stor_max_add"]), T),
                Stor_min_add = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Stor_min_add"]), T),
                Inv_mode = inv_type(node["Data"]["InvestmentDataStorage"]["Inv_mode"]),
                Rate_start = init_capstart(node["Data"]["InvestmentDataStorage"]["Rate_start"]),
                Stor_start = init_capstart(node["Data"]["InvestmentDataStorage"]["Stor_start"]),
                Rate_increment = timeprofile(input_shape(init_capincrement(node["Data"]["InvestmentDataStorage"]["Rate_increment"])), T),
                Stor_increment = timeprofile(input_shape(init_capincrement(node["Data"]["InvestmentDataStorage"]["Stor_increment"])), T),
                Life_mode = lifemode(node["Data"]["InvestmentDataStorage"]["Life_mode"]),
                Lifetime = timeprofile(input_shape(node["Data"]["InvestmentDataStorage"]["Lifetime"]), T)
        )
        ]
    else
        extra_data = [EnergyModelsBase.EmptyData()]
    end

    return extra_data
end

