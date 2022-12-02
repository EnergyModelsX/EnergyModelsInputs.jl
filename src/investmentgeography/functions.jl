"""
    create_extra_data_trans(transmission, transmissionmodes, modeltype::EnergyModelsInvestments.InvestmentModel,T::TimeStructure)

The function is used to create the extra data of a transmission line when using the
`EnergyModelsInvestments.jl` with `Geography.jl`.
"""
function create_extra_data_trans(transmission, transmissionmodes, modeltype::EnergyModelsInvestments.InvestmentModel,T::TimeStructure)
    if :Data ∈ keys(transmission) && :InvestmentModels ∈ keys(transmission[:Data])
        extra_data= Dict("InvestmentModels" => Dict{EnergyModelsGeography.TransmissionMode, Data}())

        for (tm,v) ∈ pairs(transmission[:Data][:InvestmentModels])
            transmission_mode = transmissionmodes[findfirst(x -> x.Name==String(tm), transmissionmodes)]
            
            if !isnothing(transmission_mode)
                extra_data["InvestmentModels"][transmission_mode] = EnergyModelsInvestments.TransInvData(
                    Capex_trans    = timeprofile(input_shape(v[:Capex_trans]), T),
                    Trans_max_inst = timeprofile(input_shape(v[:Trans_max_inst]), T),
                    Trans_max_add  = timeprofile(input_shape(v[:Trans_max_add]), T),
                    Trans_min_add  = timeprofile(input_shape(v[:Trans_min_add]), T),
                    Inv_mode       = inv_type(v[:Inv_mode]),
                    Trans_start    = init_capstart(v[:Trans_start]),
                    Trans_increment = timeprofile(input_shape(init_capincrement(v[:Trans_increment])), T),
                )
            else
                error("$(tm) not found in transmission modes")
            end
        end

        #if intersect(transmission[:Modes],[String(x) for x ∈ keys(transmission[:Data][:InvestmentModels])])
        tm_wo_data = setdiff(transmission[:Modes], [String(x) for x ∈ keys(transmission[:Data][:InvestmentModels])])
        if !isempty(tm_wo_data)

            for tm ∈ setdiff(transmission[:Modes], [String(x) for x ∈ keys(transmission[:Data][:InvestmentModels])])
                transmission_mode = transmissionmodes[findfirst(x-> x.Name==String(tm), transmissionmodes)]

                if !isnothing(transmission_mode)
                    extra_data["InvestmentModels"][transmission_mode] = EnergyModelsBase.EmptyData()
                else
                    error("$(tm) not found in transmission modes")
                end
            end
        end
    else
        extra_data = Dict("" => EnergyModelsBase.EmptyData())
    end

    return extra_data
end