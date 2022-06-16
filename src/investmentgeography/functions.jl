function create_extra_data_trans(transmission, modeltype::InvestmentModels.InvestmentModel,T::TimeStructures.TimeStructure)
    if isempty(node["Data"])
        extra_data = Dict(""=> EnergyModelsBase.EmptyData())
    else
        extra_data = Dict("InvestmentModels" => InvestmentModels.TransInvData(
        Capex_trans = timeprofile(input_shape(node["Data"]["Capex_Cap"]),T),
        Trans_max_inst = timeprofile(input_shape(node["Data"]["Cap_max_inst"]),T),
        Trans_max_add = timeprofile(input_shape(node["Data"]["Cap_max_add"]),T),
        Trans_min_add = timeprofile(input_shape(node["Data"]["Cap_min_add"]),T),
        Inv_mode = inv_type(node["Data"]["Inv_mode"]),
        Trans_start = init_capstart(node["Data"]["Cap_start"]),
        Trans_increment = timeprofile(input_shape(init_capincrement(node["Data"]["Cap_increment"])),T),
        ))
    end
    return extra_data
end