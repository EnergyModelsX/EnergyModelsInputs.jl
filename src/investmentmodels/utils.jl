function input_shape(x::Nothing)
    return nothing
end

function init_capstart(x)
    return nothing
end

function init_capstart(x::Real)
    return x
end

function init_capincrement(x::Array)
    return x
end

function init_capincrement(x::Real)
    return x
end

function init_capincrement(x)
    return 0
end

function inv_type(inv::String)
    if inv == "DiscreteInvestment"
        return InvestmentModels.DiscreteInvestment()
    elseif inv == "IntegerInvestment"
        return InvestmentModels.IntegerInvestment()
    elseif inv == "ContinuousInvestment"
        return InvestmentModels.ContinuousInvestment()
    elseif inv == "SemiContinuousInvestment"
        return InvestmentModels.SemiContinuousInvestment()
    elseif inv == "FixedInvestment"
        return InvestmentModels.FixedInvestment()
    elseif inv == "IndividualInvestment"
        return InvestmentModels.IndividualInvestment()
    else
        return InvestmentModels.ContinuousInvestment() 
    end
end

function inv_type(inv::Nothing)
    return InvestmentModels.ContinuousInvestment()
end

function lifemode(mode::String)
    if mode == "UnlimitedLife"
        return InvestmentModels.UnlimitedLife()
    elseif mode == "StudyLife"
        return InvestmentModels.StudyLife()
    elseif mode == "PeriodLife"
        return InvestmentModels.PeriodLife()
    elseif mode == "RollingLife"
        return InvestmentModels.RollingLife()
    else
        return InvestmentModels.UnlimitedLife()
    end
end

function lifemode(mode::Nothing)
    return InvestmentModels.UnlimitedLife()
end
