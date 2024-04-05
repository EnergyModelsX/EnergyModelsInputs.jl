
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
        return BinaryInvestment()
    elseif inv == "DiscreteInvestment"
        return DiscreteInvestment()
    elseif inv == "ContinuousInvestment"
        return ContinuousInvestment()
    elseif inv == "SemiContiInvestment"
        return SemiContinuousInvestment()
    elseif inv == "FixedInvestment"
        return FixedInvestment()
    elseif inv == "SemiContinuousOffsetInvestment"
        return SemiContinuousOffsetInvestment()
    else
        return ContinuousInvestment()
    end
end

function CEM.inv_type(inv::Nothing)
    return ContinuousInvestment()
end

"""
    lifemode(mode::String)

The function maps the lifetime mode string given to the julia lifetime mode.
"""
function CEM.lifemode(mode::String)
    if mode == "UnlimitedLife"
        return UnlimitedLife()
    elseif mode == "StudyLife"
        return StudyLife()
    elseif mode == "PeriodLife"
        return PeriodLife()
    elseif mode == "RollingLife"
        return RollingLife()
    else
        return UnlimitedLife()
    end
end

function CEM.lifemode(mode::Nothing)
    return UnlimitedLife()
end
