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
    idx = findfirst(x -> p_id == x.id, 𝒫)
    isnothing(idx) && error(
        "The resource string `$(p_id)` is used within a declaration, but not defined" *
        " in the file `resources.yml`. Please check that you do not have a typo.",
    )
    return 𝒫[idx]
end

"""
    time_profile(x::String, ts::TimeStructure, dir_data::String)
    time_profile(x::AbstractDict, ts::TimeStructure, _::String)
    time_profile(x::Real, ts::TimeStructure, _::String)
    time_profile(x::Vector{<:Real}, ts::TimeStructure, _::String)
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
- **`x::AbstractDict`**:
  A profile with the keys `type` and `values`, read like a CSV file.

  The types and their `values` are:
  - **`operational`**, **`partition`**: An array of numbers.
  - **`strategic`**, **`representative`**, **`scenario`**: An array of numbers or nested
    profiles.
  - **`strategic_stochastic`**: One array per strategic period with the values of its
    branches (numbers or nested profiles).

  Nested profiles follow the order of the time structure: `strategic` or
  `strategic_stochastic`, `representative`, `scenario`, and `operational` or `partition`.
  Levels may be skipped. `operational` and `partition` cannot be mixed in one profile. Other
  input throws an `ArgumentError`.
- **`x::Real`**: A `FixedProfile(x)`.
- **`x::Vector{<:Real}`**: A `StrategicProfile(x)`.
- **`x::Nothing`**: A `FixedProfile(0)`.
"""
function time_profile(x::String, ts::TimeStructure, dir_data::String)
    df = CSV.read(normpath(dir_data, x), DataFrame, comment="#")
    metadata!(df, "file", x; style=:note)
    sort!(df)
    return _time_profile(df, ts)
end
function time_profile(x::AbstractDict, ts::TimeStructure, _::String)
    prof = _time_profile(x, ts)
    if _has_type(x, "operational") && _has_type(x, "partition")
        throw(
            ArgumentError(
                "The profile `{type: $(x["type"]), ...}` contains both the types " *
                "`operational` and `partition`. Please use only one of them.",
            ),
        )
    end
    return prof
end
time_profile(x::Real, ts::TimeStructure, _::String) = FixedProfile(x)
time_profile(x::Vector{<:Real}, ts::TimeStructure, _::String) = StrategicProfile(x)
time_profile(x::Vector{<:Vector}, ts::TimeStructure, _::String) = throw(
    ArgumentError(
        "An array of arrays is not supported as profile. Please use a profile with the " *
        "keys `type` and `values` or a CSV file instead.",
    ),
)
time_profile(x::Nothing, ts::TimeStructure, _::String) = FixedProfile(0)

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
        throw(
            ArgumentError(
                "The CSV file `$(metadata(df, "file", ""))` has several values for the " *
                "same operational time structure, but neither the column `op` nor " *
                "`part`. Please add one of the columns.",
            ),
        )
    end
end

function _time_profile(x::AbstractDict, ts::TimeStructure)
    if !haskey(x, "type") || !haskey(x, "values")
        throw(ArgumentError("A profile requires the keys `type` and `values`."))
    end
    if !haskey(PROFILE_MAP, x["type"])
        valid = join(["`$(t)`" for t ∈ sort(collect(keys(PROFILE_MAP)))], ", ")
        throw(
            ArgumentError(
                "The profile type `$(x["type"])` is not valid. The valid types are " *
                "$(valid).",
            ),
        )
    end
    return _time_profile(PROFILE_MAP[x["type"]], x["values"], ts)
end
_time_profile(x::Real, ts::TimeStructure) = FixedProfile(x)
_time_profile(x::Union{AbstractString,AbstractVector,Nothing}, ::TimeStructure) = throw(
    ArgumentError("The entry `$(x)` of a profile is neither a number nor a profile."),
)

function _time_profile(T::Type{<:StrategicProfile}, vals, ts::TwoLevel)
    return T([_time_profile(v, ts.operational[min(i, end)]) for (i, v) ∈ enumerate(vals)])
end
function _time_profile(T::Type{<:StrategicProfile}, vals, ts::TwoLevelTree)
    sps = strategic_periods(first(strategic_scenarios(ts)))
    return T([_time_profile(v, sps[min(i, end)].operational) for (i, v) ∈ enumerate(vals)])
end
function _time_profile(T::Type{<:StrategicStochasticProfile}, vals, ts::TwoLevelTree)
    return T([
        [
            _time_profile(v, TS.get_strat_node(ts, sp, branch).operational)
        for (branch, v) ∈ enumerate(branches)]
    for (sp, branches) ∈ enumerate(vals)])
end
function _time_profile(T::Type{<:RepresentativeProfile}, vals, ts::RepresentativePeriods)
    return T([_time_profile(v, ts.rep_periods[min(i, end)]) for (i, v) ∈ enumerate(vals)])
end
function _time_profile(T::Type{<:ScenarioProfile}, vals, ts::OperationalScenarios)
    return T([_time_profile(v, ts.scenarios[min(i, end)]) for (i, v) ∈ enumerate(vals)])
end
function _time_profile(
    T::Type{<:Union{OperationalProfile,PartitionProfile}},
    vals::AbstractVector{<:Real},
    ts::SimpleTimes,
)
    return T(collect(mapreduce(typeof, promote_type, vals), vals))
end
function _time_profile(
    T::Type{<:Union{OperationalProfile,PartitionProfile}},
    vals,
    ts::SimpleTimes,
)
    throw(
        ArgumentError(
            "The `values` of a profile of type `$(_profile_type(T))` must be numbers.",
        ),
    )
end
_time_profile(T::Type{<:TimeProfile}, vals, ts::TwoLevel) =
    _time_profile(T, vals, first(ts.operational))
_time_profile(T::Type{<:TimeProfile}, vals, ts::TwoLevelTree) =
    _time_profile(T, vals, ts.root.operational)
_time_profile(T::Type{<:TimeProfile}, vals, ts::RepresentativePeriods) =
    _time_profile(T, vals, first(ts.rep_periods))
_time_profile(T::Type{<:TimeProfile}, vals, ts::OperationalScenarios) =
    _time_profile(T, vals, first(ts.scenarios))
function _time_profile(T::Type{<:TimeProfile}, vals, ts::SimpleTimes)
    throw(
        ArgumentError(
            "The profile type `$(_profile_type(T))` does not fit the time structure. " *
            "Nested profiles must follow the order of the time structure: `strategic` or " *
            "`strategic_stochastic`, `representative`, `scenario`, and `operational` or " *
            "`partition`.",
        ),
    )
end

_has_type(x::AbstractDict, type::String) = x["type"] == type || _has_type(x["values"], type)
_has_type(x::AbstractVector, type::String) = any(v -> _has_type(v, type), x)
_has_type(x, type::String) = false

_profile_type(T::Type{<:TimeProfile}) = findfirst(t -> T <: t, PROFILE_MAP)

"""
    match_node(node_id::String, 𝒩::Vector{<:EMB.Node}; prefix::String="")

Find and return the node with the id `node_id` in all nodes `𝒩`.

A node whose id is equal to `node_id` or to `prefix * node_id` is preferred. The `prefix`
is the prefix of the node ids, *e.g.*, the area id in `EnergyModelsGeography`. Otherwise,
the first node whose id contains `node_id` is returned. A warning lists all candidates if
several node ids contain `node_id`.
"""
function match_node(node_id::String, 𝒩::Vector{<:EMB.Node}; prefix::String="")
    # Identify the node with the exact id, if it exists, or otherwise the first node whose
    # id contains `node_id` and the number of these nodes
    full_id = prefix * node_id
    n_match = nothing
    n_count = 0
    for n ∈ 𝒩
        n_id = String(n.id)
        if n_id == full_id || n_id == node_id
            n_match = n
            n_count = 1
            break
        elseif occursin(node_id, n_id)
            isnothing(n_match) && (n_match = n)
            n_count += 1
        end
    end
    isnothing(n_match) && error(
        "The node string `$(node_id)` is used within a declaration, but not defined " *
        "in the case file. Please check that you do not have a typo.",
    )
    if n_count > 1
        cand = join(["`$(n.id)`" for n ∈ 𝒩 if occursin(node_id, String(n.id))], ", ")
        @warn(
            "The node string `$(node_id)` is contained in the ids of several nodes " *
            "($(cand)). The node `$(n_match.id)` is used. Please use the full node id.",
        )
    end
    return n_match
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
    element_type_map(::Type{<:EMB.Node})
    element_type_map(::Type{<:Link})

Returns the mapping of the type strings to the types of the elements of the given supertype
registered in `ELEMENT_MAP`, *e.g.*, `NODE_MAP` for `Node`s. A new supertype in
`ELEMENT_MAP` requires a new method.
"""
element_type_map(::Type{<:EMB.Node}) = NODE_MAP
element_type_map(::Type{<:Link}) = LINK_MAP

"""
    element_accessor(::Type{<:EMB.Node})
    element_accessor(::Type{<:Link})

Returns the function that extracts the elements of the given supertype registered in
`ELEMENT_MAP` from a `Case`, *e.g.*, `get_nodes` for `Node`s. The function is used in the
couplings of the `Case`. A new supertype in `ELEMENT_MAP` requires a new method.
"""
element_accessor(::Type{<:EMB.Node}) = get_nodes
element_accessor(::Type{<:Link}) = get_links

"""
    _warn_type(node_type::Type{<:EMB.Node}, ref_type::Type{<:EMB.Node}, id)

Warns that the node `id` of the type `node_type` is created with the fields of the reference
type `ref_type`, if `node_type` is not `ref_type`. It is called by the methods of
[`create_single_node`](@ref) for the abstract types `Availability`, `Source`, `NetworkNode`,
`Storage`, and `Sink`, as `node_type` has no dedicated method in this case.

A new method returning `nothing` suppresses the warning for a type that has the same fields
as the reference type, *e.g.*, `GeoAvailability` in the `EnergyModelsGeography` extension.
"""
function _warn_type(node_type::Type{<:EMB.Node}, ref_type::Type{<:EMB.Node}, id)
    node_type !== ref_type && @warn(
        "No method of `create_single_node` is defined for the node type " *
        "`$(nameof(node_type))`. The node `$(id)` is hence created with the fields of a " *
        "`$(nameof(ref_type))`.",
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
