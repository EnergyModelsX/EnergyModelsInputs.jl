"""
    resource_dict(dic::Dict{String, Any},products)

Converts the strings or symbols that are keys inside a dict to elements of type `Resource`
from the package EnergyModelsBase.
"""
function resource_dict(dic::Dict{Any,Any}, products::Array{EnergyModelsBase.Resource})
    new_dic = Dict{Resource,Real}()
    for resource ∈ products
        for (k, v) ∈ pairs(dic)
            if k == resource.id
                new_dic[resource] = v
            end
        end
    end

    return new_dic
end

function resource_dict(dic::Dict{String,Any}, products::Array{EnergyModelsBase.Resource})
    new_dic = Dict{Resource,Real}()
    for resource ∈ products
        for (k, v) ∈ pairs(dic)
            if k == resource.id
                new_dic[resource] = v
            end
        end
    end

    return new_dic
end

function resource_dict(dic::Dict{Symbol,Any}, products::Array{EnergyModelsBase.Resource})
    new_dic = Dict{Resource,Real}()
    for resource ∈ products
        for (k, v) ∈ pairs(dic)
            if k == resource.id
                new_dic[resource] = v
            end
        end
    end

    return new_dic
end

function resource_dict(
    dic::Dict{Symbol,StrategicProfile{Int64}},
    products::Array{EnergyModelsBase.Resource},
)
    new_dic = Dict{Resource,StrategicProfile{Int64}}()
    for resource ∈ products
        for (k, v) ∈ pairs(dic)
            if k == resource.id
                new_dic[resource] = v
            end
        end
    end

    return new_dic
end

function resource_dict(
    dic::Dict{String,StrategicProfile{Int64}},
    products::Array{EnergyModelsBase.Resource},
)
    new_dic = Dict{Resource,StrategicProfile{Int64}}()
    for resource ∈ products
        for (k, v) ∈ pairs(dic)
            if k == resource.id
                new_dic[resource] = v
            end
        end
    end

    return new_dic
end

"""
    resource_match(string,products)

Match the strings or symbols to elements of type `Resource`
from the package EnergyModelsBase.
"""
function resource_match(res_str::AbstractString, products::Array{EnergyModelsBase.Resource})
    for resource ∈ products
        if res_str == resource.id
            return resource
        end
    end
    return
end

function inv_type()
    return
end

function init_capstart()
    return
end

function init_capincrement()
    return
end

function lifemode()
    return
end

"""
    function time_profile(string::String, ts::TimeStructure)

Creates a timeprofile for a given input `String` string corresponding to the directory of
the CSV file and `TimeStructure` ts.

The function automatically creates the minimum viable `TimeProfile` of the input data for
the given `TimeStructure`. The type of the `TimeProfile` is automatically deduced from the
headers of the column.

It is possible to include only, *e.g.*, only operational variations, even if the
`TimeStructure` has also representative periods. This approach is discouraged and it is
beneficial to not skip variations.

If the input is a `Real` or `Vector{<:Real}`, it will create a `FixedProfile` or a simple
`StrategicProfile`. This simplifies as well the usage of the input data.

The required headers are:
- **`val`**: The value of the `TimeProfile` at the corresponding periods.\n

The conditional headers are:
- **`sp`**: The `TimeProfile` has variations in strategic periods.\n
- **`rp`**: The `TimeProfile` has variations in representative periods.\n
- **`scp`**: The `TimeProfile` has variations in operational scenarios.\n
- **`op`**: The `TimeProfile` has variations in operational periods.\n
"""
function time_profile(string::String, ts::TwoLevel)
    df = CSV.read(eval(Meta.parse(string)), DataFrame, comment = "#")
    return _time_profile(df, ts)
end
function _time_profile(df::DataFrame, ts::TwoLevel)
    profile = []
    𝒯ᴵⁿᵛ = strategic_periods(ts)
    sort!(df)
    if any("sp" .== names(df))
        for t_inv ∈ 𝒯ᴵⁿᵛ
            df_sp = select!(df[in.(df.sp, t_inv.sp), :], Not(:sp))
            push!(profile, _time_profile(df_sp, t_inv.operational))
        end
        profile = convert(Array{typejoin(typeof.(profile)...)}, profile)
        return StrategicProfile(profile)
    else
        return _time_profile(df, ts.operational[1])
    end
end
function _time_profile(df::DataFrame, ts::RepresentativePeriods)
    𝒯ʳᵖ = repr_periods(ts)
    if any("rp" .== names(df))
        profile = []
        for t_rp ∈ 𝒯ʳᵖ
            df_rp = select(df[in.(df.rp, t_rp.rper), :], Not(:rp))
            push!(profile, _time_profile(df_rp, t_rp.operational))
        end
        profile = convert(Array{typejoin(typeof.(profile)...)}, profile)
        return RepresentativeProfile(profile)
    else
        return _time_profile(df, ts.rep_periods[1])
    end
end
function _time_profile(df::DataFrame, ts::OperationalScenarios)
    𝒯ˢᶜ = opscenarios(ts)
    if any("scp" .== names(df))
        profile = []
        for t_scp ∈ 𝒯ˢᶜ
            println(t_scp)
            df_scp = select(df[in.(df.scp, t_scp.scen), :], Not(:scp))
            push!(profile, _time_profile(df_scp, t_scp.operational))
        end
        profile = convert(Array{typejoin(typeof.(profile)...)}, profile)
        return ScenarioProfile(profile)
    else
        return _time_profile(df, ts.scenarios[1])
    end
end
function _time_profile(df::DataFrame, ts::SimpleTimes)
    vals = df[!, :val]
    if any("op" .== names(df))
        return OperationalProfile(vals)
    else
        return FixedProfile(vals[1])
    end
end

time_profile(x::Real, ts::TimeStructure) = FixedProfile(x)
time_profile(x::Vector{<:Real}, ts::TimeStructure) = StrategicProfile(x)
time_profile(x::Nothing, ts::TimeStructure) = FixedProfile(0)
