"""
    create_extra_data(node, nodetype, modeltype::InvestmentModels.InvestmentModel, T::TimeStructure)

The function is used to create the extra data of a node when using the InvestmentModels package.
"""
function create_extra_data(node, nodetype, modeltype::EnergyModelsInvestments.InvestmentModel, T::TimeStructure)
    if "InvestmentModels" ∈ keys(node["Data"])
        extra_data = Dict(
            "InvestmentModels" => EnergyModelsInvestments.extra_inv_data(
                Capex_Cap = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Capex_Cap"]), T),
                Cap_max_inst = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Cap_max_inst"]), T),
                Cap_max_add = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Cap_max_add"]), T),
                Cap_min_add = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Cap_min_add"]), T),
                Inv_mode = inv_type(node["Data"]["InvestmentModels"]["Inv_mode"]),
                Cap_start = init_capstart(node["Data"]["InvestmentModels"]["Cap_start"]),
                Cap_increment = timeprofile(input_shape(init_capincrement(node["Data"]["InvestmentModels"]["Cap_increment"])), T),
                Life_mode = lifemode(node["Data"]["InvestmentModels"]["Life_mode"]),
                Lifetime = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Lifetime"]), T),
            )
        )
    else
        extra_data = Dict("" => EnergyModelsBase.EmptyData())
    end
    
    return extra_data
end

"""
    create_extra_data_stor(node, nodetype, modeltype::InvestmentModels.InvestmentModel, T::TimeStructure)

The function is used to create the extra data of a storage node when using the InvestmentModels package.
"""
function create_extra_data_stor(node, nodetype, modeltype::EnergyModelsInvestments.InvestmentModel, T::TimeStructure)
    if "InvestmentModels" ∈ keys(node["Data"])
        extra_data = Dict(
            "InvestmentModels" => EnergyModelsInvestments.extra_inv_data(
                Capex_rate = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Capex_rate"]), T),
                Rate_max_inst = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Rate_max_inst"]), T),
                Rate_max_add = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Rate_max_add"]), T),
                Rate_min_add = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Rate_min_add"]), T),
                Capex_stor = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Capex_stor"]), T),
                Stor_max_inst = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Stor_max_inst"]), T),
                Stor_max_add = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Stor_max_add"]), T),
                Stor_min_add = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Stor_min_add"]), T),
                Inv_mode = inv_type(node["Data"]["InvestmentModels"]["Inv_mode"]),
                Rate_start = init_capstart(node["Data"]["InvestmentModels"]["Rate_start"]),
                Stor_start = init_capstart(node["Data"]["InvestmentModels"]["Stor_start"]),
                Rate_increment = timeprofile(input_shape(init_capincrement(node["Data"]["InvestmentModels"]["Rate_increment"])), T),
                Stor_increment = timeprofile(input_shape(init_capincrement(node["Data"]["InvestmentModels"]["Stor_increment"])), T),
                Life_mode = lifemode(node["Data"]["InvestmentModels"]["Life_mode"]),
                Lifetime = timeprofile(input_shape(node["Data"]["InvestmentModels"]["Lifetime"]), T)
            )
        )
    else
        extra_data = Dict("" => EnergyModelsBase.EmptyData())
    end

    return extra_data
end

"""
    create_globaldata(folder, products, T, storyline::StorylineType, modeltype::InvestmentModels.InvestmentModel)

This function reads the `GlobalData` from Global_Data.json in the given folder and
`storyline` of Default subfolder when using the `InvestmentModels.jl` package.
"""
function create_globaldata(folder, products, T, storyline::StorylineType, modeltype::EnergyModelsInvestments.InvestmentModel)
    #data = JSON.parsefile("$(folder)\\Global_Data.json")
    if isfile(joinpath(folder, storyline.Name, "Global_Data.json"))
        data = JSON3.read(read(joinpath(folder, storyline.Name, "Global_Data.json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default", "Global_Data.json")))
    end

    em_lim = Dict()
    em_pr  = Dict()
    for emit ∈ EnergyModelsBase.res_sub(products, ResourceEmit)
        for (k,v) ∈ pairs(data["Emission_Limit"])
            if k == emit.id
                em_lim[emit] = timeprofile(input_shape(v), T)
            end
        end
        for (k,v) ∈ pairs(data["Emission_Price"])
            if k == emit.id
                em_pr[emit] = timeprofile(input_shape(v), T)
            end
        end
    end

    return EnergyModelsInvestments.GlobalData(em_lim, em_pr, data["Discount_Rate"])
end