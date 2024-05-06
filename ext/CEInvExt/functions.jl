"""
    create_single_extradata(extra_data, node, nodetype, modeltype::InvestmentModels.InvestmentModel, T::TimeStructure, 𝒫, datatype::Type{InvData})

The function is used to add the extra data of a node when using the InvestmentModels package.
"""
function CEM.create_single_extradata(
    extra_data,
    nodedata_inv,
    nodetype,
    modeltype::InvestmentModel,
    T::TimeStructure,
    𝒫,
    datatype::Type{InvData},
)
    push!(
        extra_data,
        InvData(
            capex_cap = time_profile(nodedata_inv["CAPEX"], T),
            cap_max_inst = time_profile(nodedata_inv["Maximum Installed Capacity"], T),
            cap_max_add = time_profile(nodedata_inv["Maximum Capacity Addition"], T),
            cap_min_add = time_profile(nodedata_inv["Minimum Capacity Addition"], T),
            inv_mode = INVTYPE_MAP[nodedata_inv["Investment Mode"]](),
            cap_start = init_capstart(nodedata_inv["Start Capacity"]),
            cap_increment = time_profile(
                init_capincrement(nodedata_inv["Capacity Increment"]),
                T,
            ),
            life_mode = LIFEMODE_MAP[nodedata_inv["Lifetime Mode"]](),
            lifetime = time_profile(nodedata_inv["Lifetime"], T),
        ),
    )

    return extra_data
end

"""
    create_single_extradata(extra_data, node, nodetype::Type{RefStorage}, modeltype::InvestmentModels.InvestmentModel, T::TimeStructure, 𝒫, datatype::Type{InvDataStorage})

The function is used to create the extra data of a storage node when using the EnergyModelsInvestments package.
"""
function CEM.create_single_extradata(
    extra_data,
    nodedata_inv,
    nodetype::Type{RefStorage},
    modeltype::InvestmentModel,
    T::TimeStructure,
    𝒫,
    datatype::Type{InvDataStorage},
)
    push!(
        extra_data,
        InvDataStorage(
            capex_rate = time_profile(nodedata_inv["CAPEX for Storage Rate"], T),
            rate_max_inst = time_profile(
                nodedata_inv["Maximum Installed Storage Rate"],
                T,
            ),
            rate_max_add = time_profile(nodedata_inv["Maximum Added Storage Rate"], T),
            rate_min_add = time_profile(nodedata_inv["Minimum Added Storage Rate"], T),
            capex_stor = time_profile(nodedata_inv["Capex for Storage Volume"], T),
            stor_max_inst = time_profile(
                nodedata_inv["Maximum Installed Storage Volume"],
                T,
            ),
            stor_max_add = time_profile(
                nodedata_inv["Maximum Added Storage Volume"],
                T,
            ),
            stor_min_add = time_profile(
                nodedata_inv["Minimum Added Storage Volume"],
                T,
            ),
            inv_mode = INVTYPE_MAP[nodedata_inv["Investment Mode"]](),
            rate_start = init_capstart(nodedata_inv["Start Storage Rate"]),
            stor_start = init_capstart(nodedata_inv["Start Storage Volume"]),
            rate_increment = time_profile(
                init_capincrement(nodedata_inv["Storage Rate Increment"]),
                T,
            ),
            stor_increment = time_profile(
                init_capincrement(nodedata_inv["Storage Volume Increment"]),
                T,
            ),
            life_mode = LIFEMODE_MAP[nodedata_inv["Lifetime Mode"]](),
            lifetime = time_profile(nodedata_inv["Lifetime"], T),
        ),
    )

    return extra_data
end
