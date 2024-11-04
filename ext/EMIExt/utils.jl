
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

function init_capstart(x::Array)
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
