"""
    create_extra_data_trans(transmission, transmissionmodes, modeltype::EnergyModelsInvestments.InvestmentModel,T::TimeStructure)

The function is used to create the extra data of a transmission line when using the
`EnergyModelsInvestments.jl` with `Geography.jl`.
"""
function CEM.create_extra_data(transmission, transmissiontype::Type{<:TransmissionMode}, modeltype::EnergyModelsInvestments.InvestmentModel,T::TimeStructure)
    if "Data" ∈ keys(transmission) && "InvestmentData" ∈ keys(transmission["Data"])
        transdata_inv = transmission["Data"]["InvestmentData"]
        extra_data= [EnergyModelsInvestments.TransInvData(
                    capex_trans    = CEM.time_profile(transdata_inv["CAPEX"], T),
                    trans_max_inst = CEM.time_profile(transdata_inv["Maximum Installed Transmission Capacity"], T),
                    trans_max_add  = CEM.time_profile(transdata_inv["Maximum Transmission Capacity Addition"], T),
                    trans_min_add  = CEM.time_profile(transdata_inv["Minimum Transmission Capacity Addition"], T),
                    inv_mode       = CEM.inv_type(transdata_inv["Investment Mode"]),
                    trans_start    = CEM.init_capstart(transdata_inv["Start Transmission Capacity"]),
                    trans_increment = CEM.time_profile(CEM.init_capincrement(transdata_inv["Transmission Capacity Increment"]), T),
                    capex_trans_offset = CEM.time_profile(CEM.init_capincrement(transdata_inv["Transmission Capacity CAPEX Offset"]), T),
                )]
    else
        extra_data = [EnergyModelsBase.EmptyData()]
    end

    return extra_data
end