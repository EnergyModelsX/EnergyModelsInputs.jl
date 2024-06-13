"""
    create_single_extradata(extra_data, casedata, transmission, transmissionmodes, modeltype::InvestmentModel, datatype::Type{TransInvData}, casetype)

The function is used to add the extra data of a transmission line when using the
`EnergyModelsInvestments.jl` with `EnergyModelsGeography.jl`.
"""
function CEM.create_single_extradata(
    extra_data,
    casedata,
    transdata_inv,
    transmissiontype::Type{<:TransmissionMode},
    modeltype::InvestmentModel,
    datatype::Type{TransInvData},
    casetype,
)
    T = CEM.time_structure(casedata)
    push!(
        extra_data,
        TransInvData(
            capex_trans = time_profile(transdata_inv["invest_CAPEX"], T),
            trans_max_inst = time_profile(
                transdata_inv["invest_capacity_max_installed"],
                T,
            ),
            trans_max_add = time_profile(transdata_inv["invest_capacity_max_add"], T),
            trans_min_add = time_profile(transdata_inv["invest_capacity_min_add"], T),
            inv_mode = CEI.INVTYPE_MAP[transdata_inv["invest_investment_mode"]](),
            trans_start = CEI.init_capstart(transdata_inv["invest_start_capacity"]),
            trans_increment = time_profile(
                CEI.init_capincrement(transdata_inv["invest_capacity_increment"]),
                T,
            ),
            capex_trans_offset = time_profile(
                CEI.init_capincrement(transdata_inv["invest_CAPEX_offset"]),
                T,
            ),
        ),
    )
    return extra_data
end
