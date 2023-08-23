"""
    create_extra_data_trans(transmission, transmissionmodes, modeltype::EnergyModelsInvestments.InvestmentModel,T::TimeStructure)

The function is used to create the extra data of a transmission line when using the
`EnergyModelsInvestments.jl` with `Geography.jl`.
"""
function create_extra_data_trans(transmission, transmissiontype, modeltype::EnergyModelsInvestments.InvestmentModel,T::TimeStructure)
    if "Data" ∈ keys(transmission) && "InvestmentData" ∈ keys(transmission["Data"])
        extra_data= [EnergyModelsInvestments.TransInvData(
                    Capex_trans    = timeprofile(input_shape(transmission["Data"]["InvestmentData"]["Capex_trans"]), T),
                    Trans_max_inst = timeprofile(input_shape(transmission["Data"]["InvestmentData"]["Trans_max_inst"]), T),
                    Trans_max_add  = timeprofile(input_shape(transmission["Data"]["InvestmentData"]["Trans_max_add"]), T),
                    Trans_min_add  = timeprofile(input_shape(transmission["Data"]["InvestmentData"]["Trans_min_add"]), T),
                    Inv_mode       = inv_type(transmission["Data"]["InvestmentData"]["Inv_mode"]),
                    Trans_start    = init_capstart(transmission["Data"]["InvestmentData"]["Trans_start"]),
                    Trans_increment = timeprofile(input_shape(init_capincrement(transmission["Data"]["InvestmentData"]["Trans_increment"])), T),
                    Capex_trans_offset = timeprofile(input_shape(init_capincrement(transmission["Data"]["InvestmentData"]["Capex_trans_offset"])), T),
                )]
    else
        extra_data = [EnergyModelsBase.EmptyData()]
    end

    return extra_data
end