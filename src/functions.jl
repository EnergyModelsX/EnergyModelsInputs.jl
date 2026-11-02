"""
    setup_case_model(
        datafolder::String,
        type_of_model::Type{<:EnergyModel},
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
        casetype::AbstractInputCase;
        keep_tmp_files::Bool = false,
    )

The function is used to create an instance of the model. Case creation includes data reading
and model creation.

# Arguments
- `datafolder::String` is the datafolder with the input YAML files.
- `type_of_model::Type{<:EnergyModel}` is the energy model, *e.g.*, it is specified as
  `OperationalModel`. It is **NOT** the instance.
- `𝒯` is the time structure for the analysis.
- `storyline::AbstractStoryline` is the used storyline. If the storyline is not included (it
  is **NOT** a keyword argument), a `BaseStoryline()` is created. This requires that the
  base folder is called `Default`.
- `casetype::AbstractInputCase` is the considered case.

# Keyword arguments
- `keep_tmp_files::Bool = false` is a keyword argument specifying whether the merged files
  should be kept or not. If `true`, the path to that folder is given as an additional output.

# Returns
- `m` is a JuMP model based on the input files.
- `case` is a [`Case`](@extref EnergyModelsBase.Case) as used within `EnergyModelsX`.
- `modeltype` is an [`EnergyModel`](@extref EnergyModelsBase.EnergyModel) instance, based only
  on the provided `type_of_model`.
- `merge_folder` is the directory of the merged files, if `keep_tmp_files=true`.
"""
function setup_case_model(
    datafolder::String,
    type_of_model::Type{<:EnergyModel},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    casetype::AbstractInputCase;
    keep_tmp_files::Bool=false,
)
    # Create the EnergyModelsX case and model
    case_modeltype = setup_case(
        datafolder,
        type_of_model,
        𝒯,
        storyline,
        casetype;
        keep_tmp_files,
    )
    m = create_model(case_modeltype[1], case_modeltype[2])
    return m, case_modeltype...
end
function setup_case_model(
    datafolder::String,
    type_of_model::Type{<:EnergyModel},
    𝒯::TimeStructure,
    casetype::AbstractInputCase;
    keep_tmp_files::Bool=false,
)
    return setup_case_model(
        datafolder,
        type_of_model,
        𝒯,
        BaseStoryline(),
        casetype;
        keep_tmp_files,
    )
end

"""
    setup_case(
        datafolder::String,
        type_of_model::Type{<:EnergyModel},
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
        casetype::AbstractInputCase;
        keep_tmp_files::Bool = false,
    )

The function is used to create an instance of the case and the modeltype. Case creation
includes data reading and the creation of the [`Case`](@extref EnergyModelsBase.Case).

# Arguments
- `datafolder::String` is the datafolder with the input YAML files.
- `type_of_model::Type{<:EnergyModel}` is the energy model, *e.g.*, it is specified as
  `OperationalModel`. It is **NOT** the instance.
- `𝒯` is the time structure for the analysis.
- `storyline::AbstractStoryline` is the used storyline. If the storyline is not included (it
  is **NOT** a keyword argument), a `BaseStoryline()` is created. This requires that the
  base folder is called `Default`.
- `casetype::AbstractInputCase` is the considered case.

# Keyword arguments
- `keep_tmp_files::Bool = false` is a keyword argument specifying whether the merged files
  should be kept or not. If `true`, the path to that folder is given as an additional output.

# Returns
- `case` is a [`Case`](@extref EnergyModelsBase.Case) as used within `EnergyModelsX`.
- `modeltype` is an [`EnergyModel`](@extref EnergyModelsBase.EnergyModel) instance, based only
  on the provided `type_of_model`.
- `merge_folder` is the directory of the merged files, if `keep_tmp_files=true`.
"""
function setup_case(
    datafolder::String,
    type_of_model::Type{<:EnergyModel},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    casetype::AbstractInputCase;
    keep_tmp_files::Bool=false,
)
    # Create the CaseData which stores all information
    casedata, merge_folder = create_casedata(
        datafolder,
        type_of_model,
        𝒯,
        storyline,
        casetype;
        keep_tmp_files,
    )

    # Create the EnergyModelsX modeltype and case
    modeltype = get_modeltype(casedata)
    case = create_case(casedata, modeltype)

    if keep_tmp_files == true
        return case, modeltype, merge_folder
    else
        rm(merge_folder; recursive=true)
        return case, modeltype
    end
end
function setup_case(
    datafolder::String,
    type_of_model::Type{<:EnergyModel},
    𝒯::TimeStructure,
    casetype::AbstractInputCase;
    keep_tmp_files::Bool=false,
)
    return setup_case(
        datafolder,
        type_of_model,
        𝒯,
        BaseStoryline(),
        casetype;
        keep_tmp_files,
    )
end

"""
    create_casedata(
        dir_src::String,
        type_of_model::Type{<:EnergyModel},
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
        casetype::AbstractInputCase;
        keep_tmp_files = false,
    )

Create a [`CaseData`](@ref) object by merging input files from a default directory and a storyline-
specific directory.

# Arguments
- `dir_src::String` is the root directory containing the default and storyline-specific
  directories.
- `type_of_model::Type{<:EnergyModel}` is the type of the model to run, *e.g.*,
  [`OperationalModel`](@extref EnergyModelsBase.EnergyModel).
- `𝒯::TimeStructure` is the chosen time structure.
- `storyline::AbstractStoryline` is the storyline object.
- `casetype::AbstractInputCase` is the type of the case object.

# Optional Arguments
- `keep_tmp_files::Bool` = false: whether to store the merged file in a temporary or a
  permanent directory.

# Returns
- `casedata` is a [`CaseData`](@ref) object containing the case data corresponding to the
  merged data of default and the storyline.
- `dir_dest` is the path to the directory where the merged files are stored.
"""
function create_casedata(
    dir_src::String,
    type_of_model::Type{<:EnergyModel},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    casetype::AbstractInputCase;
    keep_tmp_files::Bool=false,
)
    if keep_tmp_files
        dir_dest = joinpath(
            dir_src,
            "merged",
            "$(String(nameof(typeof(casetype))))_$(name(storyline))",
        )
        if !isdir(dir_dest)
            mkpath(dir_dest)
        end
    else
        dir_dest = mktempdir(dir_src; prefix="emx_", cleanup=true)
    end

    # Load the config file for the storyline
    if !isa(storyline, BaseStoryline)
        config =
            YAML.load_file(joinpath(dir_src, name_base(storyline), "storyline_config.yml"))
    end
    for file ∈ file_names(casetype)
        # Extract the configuration key and copy the files
        # The key of the file takes precedence over the key `case`
        if isa(storyline, BaseStoryline)
            conf_type = NormalConfig()
        elseif haskey(config, file)
            conf_type = StoryConfig(config[file])
        elseif occursin("case", file) && haskey(config, "case")
            conf_type = StoryConfig(config["case"])
        else
            dir_base = name_base(storyline)
            throw(
                ArgumentError(
                    "The input file `$(file)` has no entry in the file " *
                    "`storyline_config.yml` of the folder `$(dir_base)`. Please add the " *
                    "key `$(file)` with the value `normal` or `deep`.",
                ),
            )
        end
        cp_input!(dir_src, dir_dest, file, conf_type, storyline)
    end

    # Merge the individual files into a single file for the application of merge keys
    merge_case!(dir_dest, casetype, storyline)
    merged_data = YAML.load_file(joinpath(dir_dest, name(casetype) * "_merged.yml"))

    # Create the individual fields of `CaseData`
    𝒫 = create_resources(abspath(dir_src), dir_dest, 𝒯, storyline, casetype)
    modeltype = create_modeltype(type_of_model, abspath(dir_src), dir_dest, 𝒫, 𝒯, storyline)
    case_desc = create_casedesc(merged_data, casetype, storyline)

    # Create the `CaseData` instance
    if haskey(merged_data, "path_time_profiles")
        dir_data = abspath(dir_src, merged_data["path_time_profiles"])
    else
        dir_data = abspath(dir_src)
    end
    casedata = CaseData(
        dir_data,
        casetype,
        storyline,
        case_desc,
        𝒯,
        𝒫,
        modeltype,
        AbstractExtraCaseData[],
    )

    return casedata, dir_dest
end

"""
    create_casedesc(data::Dict, casetype::AbstractInputCase, storyline::AbstractStoryline)
    create_casedesc(data::Dict)

Returns a [`AbstractCaseDesc`](@ref) based on the loaded merged case file, loaded in `data`
and the storyline.
The default behavior returns a [`CaseDesc`](@ref) utilizing the stored values of the keys
`"techs"` and `"links"` (if present) to return a [`CaseDesc`](@ref).

If the input is limited to a dictionary, it utilizes the default behavior.

# Arguments
- `data::Dict` is the data loaded from the merged YAML file.
- `casetype::AbstractInputCase` is the input case.
- `storyline` is the storyline object.
"""
create_casedesc(data::Dict, casetype::AbstractInputCase, storyline::AbstractStoryline) =
    create_casedesc(data)
function create_casedesc(data::Dict)
    data_techs = copy(data["techs"])
    data_links = haskey(data, "links") ? copy(data["links"]) : Dict()

    if haskey(data, "future_values")
        return FVCaseDesc(data_techs, data_links, copy(data["future_values"]))
    else
        return CaseDesc(data_techs, data_links)
    end
end

"""
    create_modeltype(
        type::Type{OperationalModel},
        dir_data::String,
        dir_dest::String,
        𝒫::Vector{<:Resource},
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
    )

Creates and returns the [`EnergyModel`](@extref EnergyModelsBase.EnergyModel) instance for
the energy model.

# Arguments
- `type::Type{<:EnergyModel}` is the type of the energy model that should be created.
- `dir_data::String` is the absolute path of the main directory.
- `dir_dest::String` is the directory where the YAML file is located.
- `𝒫::Vector{<:Resource}` is the vector of [`Resource`](@extref EnergyModelsBase.Resource)s
  used in the model.
- `𝒯::TimeStructure` is the chosen time structure for the model.
- `storyline::AbstractStoryline` is the storyline object.
"""
function create_modeltype(
    type::Type{OperationalModel},
    dir_data::String,
    dir_dest::String,
    𝒫::Vector{<:Resource},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    # Read the global data and create the modeltype
    data = YAML.load_file(joinpath(dir_dest, "global_data.yml"))
    co2_name = haskey(data, "co2_instance") ? data["co2_instance"] : "CO2"
    return OperationalModel(
        resource_dict(Dict(data["emission_limit"]), 𝒫, 𝒯, dir_data),
        resource_dict(Dict(data["emission_price"]), 𝒫, 𝒯, dir_data),
        match_resource(co2_name, 𝒫),
    )
end

"""
    create_case(casedata::AbstractCaseData, modeltype::EnergyModel)

Returns an instance of [`Case`](@extref EnergyModelsBase.Case) which can be used for a model
in `EnergyModelsX`.

The default approach creates a standard `EnergyModelsBase` case type, that is with `Node`s
and `Link`s. The function can be extended through the model type.
"""
function create_case(casedata::AbstractCaseData, modeltype::EnergyModel)
    # Create (or extract) the individual entries for the `Case` type
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)
    𝒩, ℒ = create_node_links("", casedata, modeltype)

    return Case(𝒯, 𝒫, [𝒩, ℒ])
end

"""
    create_node_links(prefix::String, casedata::AbstractCaseData, modeltype::EnergyModel)
    create_node_links(prefix::String, casedata::AbstractCaseData, casedesc::AbstractCaseDesc, modeltype::EnergyModel)

Returns the complete set of nodes `𝒩` and links `ℒ` for the given case data `casedata`.
"""
create_node_links(prefix::String, casedata::AbstractCaseData, modeltype::EnergyModel) =
    create_node_links(prefix, casedata, case_desc(casedata), modeltype)
function create_node_links(
    prefix::String,
    casedata::AbstractCaseData,
    casedesc::AbstractCaseDesc,
    modeltype::EnergyModel,
)
    # Create the nodes and the direct links
    𝒩 = create_nodes(prefix, casedata, casedesc, modeltype)
    ℒᵈⁱʳ, 𝒩ᵈⁱʳ, 𝒫ᵈⁱʳ = create_links(𝒩, casedata, casedesc, modeltype; prefix)

    # Add the availability node, if necessary
    n_av = filter(n -> isa(n, Availability), 𝒩)
    𝒩ᵃᵛ = setdiff(𝒩, vcat(𝒩ᵈⁱʳ, n_av))
    if isempty(n_av)
        𝒩, ℒᵃᵛ = create_availability_links(prefix, casedata, 𝒩, 𝒩ᵃᵛ, 𝒫ᵈⁱʳ)
    else
        𝒩, ℒᵃᵛ = create_availability_links(𝒩, 𝒩ᵃᵛ, n_av[1])
    end
    ℒ = vcat(ℒᵈⁱʳ, ℒᵃᵛ)
    return 𝒩, ℒ
end

"""
    create_availability_links(prefix::String, casedata::CaseData, 𝒩::Vector{<:EMB.Node}, 𝒩ᵃᵛ::Vector{<:EMB.Node}, 𝒫ᵈⁱʳ::Vector{<:Resource})
    create_availability_links(𝒩::Vector{<:EMB.Node}, 𝒩ᵃᵛ::Vector{<:EMB.Node}, n_av::Availability)

Returns the complete set of nodes `𝒩` and the links between the
[`Availability`](@extref EnergyModelsBase.Availability) node to `Node`s without specified
`Link`s.

If no [`Availability`](@extref EnergyModelsBase.Availability) node is specified in the input
data, it creates a [`GenAvailability`](@extref EnergyModelsBase.GenAvailability) with the
resources required based on the specified links.
"""
function create_availability_links(
    prefix::String,
    casedata::CaseData,
    𝒩::Vector{<:EMB.Node},
    𝒩ᵃᵛ::Vector{<:EMB.Node},
    𝒫ᵈⁱʳ::Vector{<:Resource},
)
    # Identify the ressources in the availability links
    𝒫ᵃᵛ = Resource[]
    for n ∈ 𝒩ᵃᵛ
        has_output(n) && append!(𝒫ᵃᵛ, outputs(n))
        has_input(n) && append!(𝒫ᵃᵛ, inputs(n))
    end

    # Identify whether the availability node is needed and create it in this case
    𝒫 = unique(vcat(𝒫ᵈⁱʳ, 𝒫ᵃᵛ))
    if isempty(𝒫)
        ℒᵃᵛ = Link[]
    else
        n_av = GenAvailability("availability", 𝒫)
        𝒩, ℒᵃᵛ = create_availability_links(push!(𝒩, n_av), 𝒩ᵃᵛ, n_av)
    end
    return  𝒩, ℒᵃᵛ
end
function create_availability_links(
    𝒩::Vector{<:EMB.Node},
    𝒩ᵃᵛ::Vector{<:EMB.Node},
    n_av::Availability,
)
    ℒᵃᵛ = Link[]
    for n ∈ 𝒩ᵃᵛ
        has_output(n) && push!(ℒᵃᵛ, create_single_link(n, n_av))
        has_input(n) && push!(ℒᵃᵛ, create_single_link(n_av, n))
    end
    return 𝒩, ℒᵃᵛ
end
