
"""
    init_capstart(x)

The function handles the initialization of the starting capacity, specifically in the case
where an unwanted format or null is given.
"""
function CEM.init_capstart(x)
    return nothing
end

function CEM.init_capstart(x::Real)
    return x
end

"""
    init_capincrement(x)

The function handles the initialization of the capacity increment, specifically in the case
where an unwanted format or null is given.
"""

function CEM.init_capincrement(x)
    return 0
end

function CEM.init_capincrement(x::Real)
    return x
end

function CEM.init_capincrement(x::Array)
    return x
end

"""
    inv_type(inv::String)

The function maps the investment type string given to the julia investment type
"""
function CEM.inv_type(inv::String)
    if inv == "BinaryInvestment"
        return EnergyModelsInvestments.BinaryInvestment()
    elseif inv == "DiscreteInvestment"
        return EnergyModelsInvestments.DiscreteInvestment()
    elseif inv == "ContinuousInvestment"
        return EnergyModelsInvestments.ContinuousInvestment()
    elseif inv == "SemiContiInvestment"
        return EnergyModelsInvestments.SemiContinuousInvestment()
    elseif inv == "FixedInvestment"
        return EnergyModelsInvestments.FixedInvestment()
    elseif inv == "SemiContinuousOffsetInvestment"
        return EnergyModelsInvestments.SemiContinuousOffsetInvestment()
    else
        return EnergyModelsInvestments.ContinuousInvestment() 
    end
end

function CEM.inv_type(inv::Nothing)
    return EnergyModelsInvestments.ContinuousInvestment()
end

"""
    lifemode(mode::String)

The function maps the lifetime mode string given to the julia lifetime mode.
"""
function CEM.lifemode(mode::String)
    if mode == "UnlimitedLife"
        return EnergyModelsInvestments.UnlimitedLife()
    elseif mode == "StudyLife"
        return EnergyModelsInvestments.StudyLife()
    elseif mode == "PeriodLife"
        return EnergyModelsInvestments.PeriodLife()
    elseif mode == "RollingLife"
        return EnergyModelsInvestments.RollingLife()
    else
        return EnergyModelsInvestments.UnlimitedLife()
    end
end

function CEM.lifemode(mode::Nothing)
    return EnergyModelsInvestments.UnlimitedLife()
end