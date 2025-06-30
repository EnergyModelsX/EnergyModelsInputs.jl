"""
    resource_dict(dict::Dict, 𝒫::Array{<:Resource})
    resource_dict(dict::Dict, 𝒫::Array{<:Resource}, ts::TimeStructure)
    resource_dict(dict::Dict, 𝒫::Array{<:ResourcEmit}, ts::TimeStructure)

Converts the strings or symbols that are keys inside a dict to elements of type `Resource`
from the package `EnergyModelsBase`.
"""
function resource_dict(dict::Dict, 𝒫::Array{<:Resource})
    new_dict = Dict{Resource,Real}()
    for (p_string, val) ∈ dict
        p = match_resource(p_string, 𝒫)
        new_dict[p] = val
    end
    T_key = typejoin(typeof.(collect(keys(new_dict)))...)
    T_val = typejoin(typeof.(collect(values(new_dict)))...)
    return Dict{T_key,T_val}(new_dict)
end
function resource_dict(dict::Dict, 𝒫::Array{<:Resource}, ts::TimeStructure)
    new_dict = Dict{Resource,TimeProfile}()
    for (p_string, val) ∈ dict
        p = match_resource(p_string, 𝒫)
        new_dict[p] = time_profile(val, ts)
    end
    new_dict = convert(
        Dict{typejoin(typeof.(keys(new_dict))...),typejoin(typeof.(values(new_dict))...)},
        new_dict,
    )
    T_key = typejoin(typeof.(collect(keys(new_dict)))...)
    T_val = typejoin(typeof.(collect(values(new_dict)))...)
    return Dict{T_key,T_val}(new_dict)
end

"""
    match_resource(p_id::AbstractString, 𝒫::Array{<:Resource})

Find and return the first instance of a resource with `p_id` in all resources `𝒫`.
"""
function match_resource(p_id::AbstractString, 𝒫::Array{<:Resource})
    return first(filter(x -> p_id == x.id, 𝒫))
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
            append!(profile, [_time_profile(df_sp, t_inv.operational)])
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
            df_rp = select(df[in.(df.rp, t_rp.rp), :], Not(:rp))
            append!(profile, [_time_profile(df_rp, t_rp.operational)])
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
            df_scp = select(df[in.(df.scp, t_scp.scen), :], Not(:scp))
            append!(profile, [_time_profile(df_scp, t_scp.operational)])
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
    StrategicProfile([OperationalProfile(y) for y ∈ x])
time_profile(x::Nothing, ts::TimeStructure) = FixedProfile(0)

"""
    match_node(node_id::String, 𝒩::Vector{<:EMB.Node})

Find and return the first instance of a node with `node_id` in all nodes `𝒩`.
"""
function match_node(node_id::String, 𝒩::Vector{<:EMB.Node})
    return 𝒩[findfirst(n -> occursin(node_id, String(n.id)), 𝒩)]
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
