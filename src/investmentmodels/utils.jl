
"""
    init_capstart(x)

The function handles the initialization of the starting capacity, specifically in the case
where an unwanted format or null is given.
"""
function init_capstart(x)
    return nothing
end

function init_capstart(x::Real)
    return x
end

"""
    init_capincrement(x)

The function handles the initialization of the capacity increment, specifically in the case
where an unwanted format or null is given.
"""

function init_capincrement(x)
    return 0
end

function init_capincrement(x::Real)
    return x
end

function init_capincrement(x::Array)
    return x
end

"""
    inv_type(inv::String)

The function maps the investment type string given to the julia investment type
"""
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

"""
    lifemode(mode::String)

The function maps the lifetime mode string given to the julia lifetime mode.
"""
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
