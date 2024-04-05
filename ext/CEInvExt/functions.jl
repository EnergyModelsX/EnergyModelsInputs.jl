"""
    create_extra_data(node, nodetype, modeltype::InvestmentModels.InvestmentModel, T::TimeStructure)

The function is used to create the extra data of a node when using the InvestmentModels package.
"""
function CEM.create_extra_data(node, nodetype, modeltype::EnergyModelsInvestments.InvestmentModel, T::TimeStructure)
    if "Data" ∈ keys(node) && !isnothing(node["Data"]) && "InvestmentData" ∈ keys(node["Data"])
        nodedata_inv = node["Data"]["InvestmentData"]
        extra_data = [EnergyModelsInvestments.InvData(
                capex_cap = CEM.time_profile(nodedata_inv["CAPEX"], T),
                cap_max_inst = CEM.time_profile(nodedata_inv["Maximum Installed Capacity"], T),
                cap_max_add = CEM.time_profile(nodedata_inv["Maximum Capacity Addition"], T),
                cap_min_add = CEM.time_profile(nodedata_inv["Minimum Capacity Addition"], T),
                inv_mode = CEM.inv_type(nodedata_inv["Investment Mode"]),
                cap_start = CEM.init_capstart(nodedata_inv["Start Capacity"]),
                cap_increment = CEM.time_profile(CEM.init_capincrement(nodedata_inv["Capacity Increment"]), T),
                life_mode = CEM.lifemode(nodedata_inv["Lifetime Mode"]),
                lifetime = CEM.time_profile(nodedata_inv["Lifetime"], T),
            )
        ]
    else
        extra_data = [EnergyModelsBase.EmptyData()]
    end
    
    return extra_data
end

"""
    create_extra_data(node, nodetype::Type{RefStorage}, modeltype::InvestmentModels.InvestmentModel, T::TimeStructure)

The function is used to create the extra data of a storage node when using the InvestmentModels package.
"""
function CEM.create_extra_data(node, nodetype::Type{RefStorage}, modeltype::EnergyModelsInvestments.InvestmentModel, T::TimeStructure)
    if "Data" ∈ keys(node) && !isnothing(node["Data"]) && "InvestmentDataStorage" ∈ keys(node["Data"])
        nodedata_inv = node["Data"]["InvestmentDataStorage"]
        extra_data = [EnergyModelsInvestments.InvDataStorage(
                capex_rate = CEM.time_profile(nodedata_inv["CAPEX for Storage Rate"], T),
                rate_max_inst = CEM.time_profile(nodedata_inv["Maximum Installed Storage Rate"], T),
                rate_max_add = CEM.time_profile(nodedata_inv["Maximum Added Storage Rate"], T),
                rate_min_add = CEM.time_profile(nodedata_inv["Minimum Added Storage Rate"], T),
                capex_stor = CEM.time_profile(nodedata_inv["Capex for Storage Volume"], T),
                stor_max_inst = CEM.time_profile(nodedata_inv["Maximum Installed Storage Volume"], T),
                stor_max_add = CEM.time_profile(nodedata_inv["Maximum Added Storage Volume"], T),
                stor_min_add = CEM.time_profile(nodedata_inv["Minimum Added Storage Volume"], T),
                inv_mode = CEM.inv_type(nodedata_inv["Investment Mode"]),
                rate_start = CEM.init_capstart(nodedata_inv["Start Storage Rate"]),
                stor_start = CEM.init_capstart(nodedata_inv["Start Storage Volume"]),
                rate_increment = CEM.time_profile(CEM.init_capincrement(nodedata_inv["Storage Rate Increment"]), T),
                stor_increment = CEM.time_profile(CEM.init_capincrement(nodedata_inv["Storage Volume Increment"]), T),
                life_mode = CEM.lifemode(nodedata_inv["Lifetime Mode"]),
                lifetime = CEM.time_profile(nodedata_inv["Lifetime"], T)
        )
        ]
    else
        extra_data = [EnergyModelsBase.EmptyData()]
    end

    return extra_data
end

