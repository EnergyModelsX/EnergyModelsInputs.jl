"""
    create_single_extradata(extra_data, transmission, transmissionmodes, modeltype::InvestmentModel,T::TimeStructure, 𝒫, datatype::Type{TransInvData})

The function is used to add the extra data of a transmission line when using the
`EnergyModelsInvestments.jl` with `EnergyModelsGeography.jl`.
"""
function CEM.create_single_extradata(
    extra_data,
    transdata_inv,
    transmissiontype::Type{<:TransmissionMode},
    modeltype::InvestmentModel,
    T::TimeStructure,
    𝒫,
    datatype::Type{TransInvData},
)
    push!(
        extra_data,
        TransInvData(
            capex_trans = time_profile(transdata_inv["CAPEX"], T),
            trans_max_inst = time_profile(
                transdata_inv["Maximum Installed Transmission Capacity"],
                T,
            ),
            trans_max_add = time_profile(
                transdata_inv["Maximum Transmission Capacity Addition"],
                T,
            ),
            trans_min_add = time_profile(
                transdata_inv["Minimum Transmission Capacity Addition"],
                T,
            ),
            inv_mode = CEI.INVTYPE_MAP[transdata_inv["Investment Mode"]](),
            trans_start = CEI.init_capstart(transdata_inv["Start Transmission Capacity"]),
            trans_increment = time_profile(
                CEI.init_capincrement(transdata_inv["Transmission Capacity Increment"]),
                T,
            ),
            capex_trans_offset = time_profile(
                CEI.init_capincrement(transdata_inv["Transmission Capacity CAPEX Offset"]),
                T,
            ),
        ),
    )
    return extra_data
end
