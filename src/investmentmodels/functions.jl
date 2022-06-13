function create_extra_data(node, nodetype, modeltype::InvestmentModels.InvestmentModel,T::TimeStructures.TimeStructure)
    if isempty(node["Data"])
        extra_data = Dict(""=> EnergyModelsBase.EmptyData())
    else
        extra_data = Dict("InvestmentModels" => InvestmentModels.extra_inv_data(
        Capex_Cap = timeprofile(input_shape(node["Data"]["Capex_Cap"]),T),
        Cap_max_inst = timeprofile(input_shape(node["Data"]["Cap_max_inst"]),T),
        Cap_max_add = timeprofile(input_shape(node["Data"]["Cap_max_add"]),T),
        Cap_min_add = timeprofile(input_shape(node["Data"]["Cap_min_add"]),T),
        Inv_mode = inv_type(node["Data"]["Inv_mode"]),
        Cap_start = init_capstart(node["Data"]["Cap_start"]),
        Cap_increment = timeprofile(input_shape(init_capincrement(node["Data"]["Cap_increment"])),T),
        Life_mode = lifemode(node["Data"]["Life_mode"]),
        Lifetime = timeprofile(input_shape(node["Data"]["Lifetime"]),T)
        ))
    end
    return extra_data
end

function create_extra_data_stor(node, nodetype, modeltype::InvestmentModels.InvestmentModel,T::TimeStructures.TimeStructure)
    if isempty(node["Data"])
        extra_data = Dict(""=> EnergyModelsBase.EmptyData())
    else
        extra_data = Dict("InvestmentModels" => InvestmentModels.extra_inv_data(
        Capex_rate = timeprofile(input_shape(node["Data"]["Capex_rate"]),T),
        Rate_max_inst = timeprofile(input_shape(node["Data"]["Rate_max_inst"]),T),
        Rate_max_add = timeprofile(input_shape(node["Data"]["Rate_max_add"]),T),
        Rate_min_add = timeprofile(input_shape(node["Data"]["Rate_min_add"]),T),
        Capex_stor = timeprofile(input_shape(node["Data"]["Capex_stor"]),T),
        Stor_max_inst = timeprofile(input_shape(node["Data"]["Stor_max_inst"]),T),
        Stor_max_add = timeprofile(input_shape(node["Data"]["Stor_max_add"]),T),
        Stor_min_add = timeprofile(input_shape(node["Data"]["Stor_min_add"]),T),
        Inv_mode = inv_type(node["Data"]["Inv_mode"]),
        Rate_start = init_capstart(node["Data"]["Rate_start"]),
        Stor_start = init_capstart(node["Data"]["Stor_start"]),
        Rate_increment = timeprofile(input_shape(init_capincrement(node["Data"]["Rate_increment"])),T),
        Stor_increment = timeprofile(input_shape(init_capincrement(node["Data"]["Stor_increment"])),T),
        Life_mode = lifemode(node["Data"]["Life_mode"]),
        Lifetime = timeprofile(input_shape(node["Data"]["Lifetime"]),T)
        ))
    end
    return extra_data
end
