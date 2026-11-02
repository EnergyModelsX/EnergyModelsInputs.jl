"""
    resource_dict(dict::Dict, 𝒫::Array{<:Resource})
    resource_dict(dict::Dict, 𝒫::Array{<:Resource}, 𝒯::TimeStructure, dir_data::String)

Returns a dictionary with the resources specified as keys and the corresponding values as
either a value or as `TimeProfile` if the time structure `𝒯` and the data directory `dir_data`
are specified.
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
function resource_dict(dict::Dict, 𝒫::Array{<:Resource}, 𝒯::TimeStructure, dir_data::String)
    new_dict = Dict{Resource,TimeProfile}()
    for (p_string, val) ∈ dict
        p = match_resource(p_string, 𝒫)
        new_dict[p] = time_profile(val, 𝒯, dir_data)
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
    p = try
        first(filter(x -> p_id == x.id, 𝒫))
    catch BoundsError
        error(
            "The resource string `$(p_id)` is used within a declaration, but not defined" *
            " in the file `resources.yml`. Please check that you do not have a typo.",
        )
    end
    return p
end

"""
    time_profile(x::String, 𝒯::TimeStructure, dir_data::String)
    time_profile(x::Real, ts::TimeStructure, _::String)
    time_profile(x::Vector{<:Real}, ts::TimeStructure, _::String)
    time_profile(x::Vector{Vector{T}}, ts::TimeStructure, _::String) where {T<:Real}
    time_profile(x::Nothing, ts::TimeStructure, _::String)

Returns a `TimeProfile` for a given input. The type of the time profile is depending on the
type of the input `x`:

- **`x::String`**:
  A minimum viable `TimeProfile` of the input data for the given `TimeStructure`. The type
  of the `TimeProfile` is automatically deduced from the headers of the column.

  It is possible to include only, *e.g.*, only operational variations, even if the
  `TimeStructure` has also representative periods. This approach is discouraged and it is
  beneficial to not skip variations.

  If the input is a `Real` or `Vector{<:Real}`, it will create a `FixedProfile` or a simple
  `StrategicProfile`. This simplifies as well the usage of the input data.

  The required headers are:
  - **`val`**: The value of the `TimeProfile` at the corresponding periods.

  The conditional headers are:
  - **`sp`**: The `TimeProfile` has variations in strategic periods.
  - **`branch`**: The `TimeProfile` has variations in the branches of a strategic period.
  - **`rp`**: The `TimeProfile` has variations in representative periods.
  - **`scp`**: The `TimeProfile` has variations in operational scenarios.
  - **`part`**: The `TimeProfile` has variations in partitions of operational periods.
  - **`op`**: The `TimeProfile` has variations in operational periods.
- **`x::Real`**: A `FixedProfile(x)`.
- **`x::Vector{<:Real}`**: A `StrategicProfile(x)`.
- **`x::Vector{Vector{T}}`**: A `StrategicProfile{OperationalProfile}` for the given input
  in which the values of each operational profile is determined by the inner `Vector`.
- **`x::Nothing`**: A `FixedProfile(0)`.
"""
function time_profile(x::String, ts::TimeStructure, dir_data::String)
    df = CSV.read(normpath(dir_data, x), DataFrame, comment="#")
    sort!(df)
    return _time_profile(df, ts)
end

filter_sp(df::DataFrame, sp::Int64) = filter(r -> r.sp == sp, df)
filter_sp_branch(df::DataFrame, sp::Int64, branch::Int64) =
    filter(r -> r.sp == sp && r.branch == branch, df)
filter_rp(df::DataFrame, rp::Int64) = filter(r -> r.rp == rp, df)
filter_scp(df::DataFrame, scp::Int64) = filter(r -> r.scp == scp, df)

function _time_profile(df::DataFrame, ts::TwoLevelTree)
    if !("sp" in names(df)) && !("branch" in names(df))
        return _time_profile(df, ts.root.operational)
    elseif !("branch" in names(df))
        sps = strategic_periods(first(strategic_scenarios(ts)))
        return StrategicProfile([
            _time_profile(filter_sp(df, i), op_ts.operational)
            for (i, op_ts) ∈ enumerate(sps)
        ])
    else
        return StrategicStochasticProfile([
            [
                _time_profile(
                    filter_sp_branch(df, sp, branch),
                    TS.get_strat_node(ts, sp, branch).operational,
                )
            for branch ∈ 1:n_branches(ts, sp)]
        for sp ∈ 1:n_strat_per(ts)])
    end
end

function _time_profile(df::DataFrame, ts::TwoLevel)
    if !("sp" in names(df)) || all(df.sp .== 1)
        return _time_profile(df, first(ts.operational))
    end

    return StrategicProfile([
        _time_profile(filter_sp(df, i), op_ts) for (i, op_ts) ∈ enumerate(ts.operational)
    ])
end

function _time_profile(df::DataFrame, ts::RepresentativePeriods)
    if !("rp" in names(df)) || all(df.rp .== 1)
        return _time_profile(df, first(ts.rep_periods))
    end

    return RepresentativeProfile([
        _time_profile(filter_rp(df, i), op_ts) for (i, op_ts) ∈ enumerate(ts.rep_periods)
    ])
end

function _time_profile(df::DataFrame, ts::OperationalScenarios)
    if !("scp" in names(df)) || all(df.scp .== 1)
        return _time_profile(df, first(ts.scenarios))
    end

    return ScenarioProfile([
        _time_profile(filter_scp(df, i), op_ts) for (i, op_ts) ∈ enumerate(ts.scenarios)
    ])
end

function _time_profile(df::DataFrame, ts::SimpleTimes)
    if !("val" in names(df))
        error("The DataFrame does not contain the required 'val' column.")
    end

    vals = df[!, :val]
    if isempty(vals)
        error("The filtered DataFrame does not contain any values in the 'val' column.")
    end

    if length(vals) == 1
        return FixedProfile(vals[1])
    elseif "op" in names(df)
        return OperationalProfile(vals)
    elseif "part" in names(df)
        return PartitionProfile(vals)
    else
        return FixedProfile(vals[1])
    end
end

time_profile(x::Real, ts::TimeStructure, _::String) = FixedProfile(x)
time_profile(x::Vector{<:Real}, ts::TimeStructure, _::String) = StrategicProfile(x)
time_profile(x::Vector{Vector{T}}, ts::TimeStructure, _::String) where {T<:Real} =
    StrategicProfile([OperationalProfile(y) for y ∈ x])
time_profile(x::Nothing, ts::TimeStructure, _::String) = FixedProfile(0)

"""
    match_node(node_id::String, 𝒩::Vector{<:EMB.Node})

Find and return the first instance of a node with `node_id` in all nodes `𝒩`.
"""
function match_node(node_id::String, 𝒩::Vector{<:EMB.Node})
    n = try
        𝒩[findfirst(n -> occursin(node_id, String(n.id)), 𝒩)]
    catch BoundsError
        error(
            "The node string `$(node_id)` is used within a declaration, but not defined " *
            "in the case file. Please check that you do not have a typo.",
        )
    end
    return n
end

"""
    map_type(type_map::Dict, data::Dict, field::String)
    map_type(type_map::Dict, key, field::String)

Returns the value registered in the mapping `type_map` (*e.g.*, `NODE_MAP`) for the string
given in the field `field` of the input data `data`, or for the string `key`.

An `ArgumentError` naming the field `field` is thrown if the string is not registered in
`type_map`.
"""
map_type(type_map::Dict, data::Dict, field::String) = map_type(type_map, data[field], field)
function map_type(type_map::Dict, key, field::String)
    haskey(type_map, key) && return type_map[key]
    throw(
        ArgumentError(
            "The type string `$(key)` of the field `$(field)` is used within a " *
            "declaration, but not registered. Please check that you do not have a typo " *
            "and that the package providing the type is loaded.",
        ),
    )
end

"""
    save_results(model::Model; directory=joinpath(pwd(),"csv_files"))

Saves the model results of all variables as CSV files. The model results are saved in a new directory.
If no directory is specified, it will create, if necessary, a new directory "csv_files" in the current
working directory and save the files in said directory.
"""
function save_results(model::Model; directory=joinpath(pwd(), "csv_files"))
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
