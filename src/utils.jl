"""
    resource_dict(dict::Dict, 𝒫::Array{<:Resource})
    resource_dict(dict::Dict, 𝒫::Array{<:Resource}, ts::TimeStructure)

Converts the strings or symbols that are keys inside a dict to elements of type `Resource`
from the package `EnergyModelsBase`.
"""
function resource_dict(dict::Dict, 𝒫::Array{<:Resource})
    new_dict = Dict{Resource,Real}()
    for (p_string, val) ∈ dict
        p = first(filter(x -> p_string == x.id, 𝒫))
        new_dict[p] = val
    end
    return new_dict
end
function resource_dict(dict::Dict, 𝒫::Array{<:Resource}, ts::TimeStructure)
    new_dict = Dict{Resource,TimeProfile}()
    for (p_string, val) ∈ dict
        p = first(filter(x -> p_string == x.id, 𝒫))
        new_dict[p] = time_profile(val, ts)
    end
    return new_dict
end

"""
    resource_match(string,𝒫)

Match the strings or symbols to elements of type `Resource`
from the package `EnergyModelsBase`.
"""
function resource_match(res_str::AbstractString, 𝒫::Array{Resource})
    return first(filter(x -> res_str == x.id, 𝒫))
end

"""
    function time_profile(string::String, 𝒯::TimeStructure)

Creates a timeprofile for a given input `String` string corresponding to the directory of
the CSV file and `TimeStructure` 𝒯.

The function automatically creates the minimum viable `TimeProfile` of the input data for
the given `TimeStructure`. The type of the `TimeProfile` is automatically deduced from the
headers of the column.

It is possible to include only, *e.g.*, only operational variations, even if the
`TimeStructure` has also representative periods. This approach is discouraged and it is
beneficial to not skip variations.

If the input is a `Real` or `Vector{<:Real}`, it will create a `FixedProfile` or a simple
`StrategicProfile`. This simplifies as well the usage of the input data.

The required headers are:
- **`val`**: The value of the `TimeProfile` at the corresponding periods.

The conditional headers are:
- **`sp`**: The `TimeProfile` has variations in strategic periods.
- **`rp`**: The `TimeProfile` has variations in representative periods.
- **`scp`**: The `TimeProfile` has variations in operational scenarios.
- **`op`**: The `TimeProfile` has variations in operational periods.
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
time_profile(x::Vector{Vector{T}}, ts::TimeStructure) where {T<:Real} =
    StrategicProfile([OperationalProfile(y) for y in x])
time_profile(x::Nothing, ts::TimeStructure) = FixedProfile(0)

"""
    to_node(node, nodes)

Find and return the first instance of a `Node` with a given name in a list of `Node`s.
"""
function to_node(node, nodes)
    return nodes[findfirst(x -> occursin(node, String(x.id)), nodes)]
end

"""
    save_results(model::Model; directory=joinpath(pwd(),"csv_files"))

Saves the model results of all variables as CSV files. The model results are saved in a new directory.
If no directory is specified, it will create, if necessary, a new directory "csv_files" in the current
working directory and save the files in said directory.
"""
function save_results(model::Model; directory = joinpath(pwd(), "csv_files"))
    vars = collect(keys(object_dictionary(model)))

    if !ispath(directory)
        mkpath(directory)
    end

    Threads.@threads for v ∈ vars
        if !isempty(model[v]) && !isa(model[v], VariableRef)
            fn = joinpath(directory, string(v) * ".csv")
            CSV.write(fn, JuMP.Containers.rowtable(value, model[v]))
        end
    end
end
