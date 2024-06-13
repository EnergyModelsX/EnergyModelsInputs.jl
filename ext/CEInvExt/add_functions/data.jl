"""
    create_single_extradata(extra_data, casedata, node, nodetype, modeltype::InvestmentModels.InvestmentModel, datatype::Type{InvData}, casetype)

The function is used to add the extra data of a node when using the InvestmentModels package.
"""
function CEM.create_single_extradata(
    extra_data,
    casedata,
    nodedata_inv,
    nodetype,
    modeltype::InvestmentModel,
    datatype::Type{InvData},
    casetype,
)
    T = CEM.time_structure(casedata)
    push!(
        extra_data,
        InvData(
            capex_cap = time_profile(nodedata_inv["invest_CAPEX"], T),
            cap_max_inst = time_profile(nodedata_inv["invest_capacity_max_installed"], T),
            cap_max_add = time_profile(nodedata_inv["invest_capacity_max_add"], T),
            cap_min_add = time_profile(nodedata_inv["invest_capacity_min_add"], T),
            inv_mode = INVTYPE_MAP[nodedata_inv["invest_investment_mode"]](),
            cap_start = init_capstart(nodedata_inv["invest_start_capacity"]),
            cap_increment = time_profile(
                init_capincrement(nodedata_inv["invest_capacity_increment"]),
                T,
            ),
            life_mode = LIFEMODE_MAP[nodedata_inv["invest_lifetime_mode"]](),
            lifetime = time_profile(nodedata_inv["invest_lifetime"], T),
        ),
    )

    return extra_data
end

"""
    create_single_extradata(extra_data, casedata, node, nodetype::Type{RefStorage}, modeltype::InvestmentModels.InvestmentModel, datatype::Type{InvDataStorage}, casetype)

The function is used to create the extra data of a storage node when using the EnergyModelsInvestments package.
"""
function CEM.create_single_extradata(
    extra_data,
    casedata,
    nodedata_inv,
    nodetype::Type{RefStorage},
    modeltype::InvestmentModel,
    datatype::Type{InvDataStorage},
    casetype,
)
    T = CEM.time_structure(casedata)
    push!(
        extra_data,
        InvDataStorage(
            capex_rate = time_profile(nodedata_inv["invest_CAPEX_rate"], T),
            rate_max_inst = time_profile(nodedata_inv["invest_rate_max_installed"], T),
            rate_max_add = time_profile(nodedata_inv["invest_rate_max_add"], T),
            rate_min_add = time_profile(nodedata_inv["invest_rate_min_add"], T),
            capex_stor = time_profile(nodedata_inv["invest_CAPEX_stor"], T),
            stor_max_inst = time_profile(nodedata_inv["invest_stor_max_installed"], T),
            stor_max_add = time_profile(nodedata_inv["invest_stor_max_add"], T),
            stor_min_add = time_profile(nodedata_inv["invest_stor_min_add"], T),
            inv_mode = INVTYPE_MAP[nodedata_inv["invest_investment_mode"]](),
            rate_start = init_capstart(nodedata_inv["invest_start_rate"]),
            stor_start = init_capstart(nodedata_inv["invest_start_stor"]),
            rate_increment = time_profile(
                init_capincrement(nodedata_inv["invest_rate_increment"]),
                T,
            ),
            stor_increment = time_profile(
                init_capincrement(nodedata_inv["invest_stor_increment"]),
                T,
            ),
            life_mode = LIFEMODE_MAP[nodedata_inv["invest_lifetime_mode"]](),
            lifetime = time_profile(nodedata_inv["invest_lifetime"], T),
        ),
    )

    return extra_data
end
