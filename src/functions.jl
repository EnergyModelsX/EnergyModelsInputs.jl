"""
    setup_case_model(
        datafolder::String,
        type_of_model::Type{<:EnergyModel},
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
        casetype::AbstractInputCase;
        keep_tmp_files::Bool = false,
    )

The function is used to create an instance of the model. Case creation includes data reading,
model creation and optimization.

# Arguments
- `datafolder::String` is the datafolder with the input YAML files.
- `type_of_model::Type{<:EnergyModel}` is the energy model, *e.g.*, it is specified as
  `OperationalModel`. It is **NOT** the instance.
- `𝒯` is the time structure for the analysis.
- `storyline::AbstractStoryline` is the used storyline. If the storyline is not included (it
  is **NOT** a keyword argument), a `RefStoryline("Default")` is created.
- `casetype::AbstractInputCase` is the considered case.

# Keyword arguments
- `keep_tmp_files::Bool = false` is a keyword argument specifting whether the merged files
  should be kept or not. If `true`, the path to that folder is given as an additional output.

# Returns
- `m` is a JuMP model based on the input files.
- `case` is a [`Case`](@extref EnergyModelsBase.Case) as used within `EnergyModelsX`.
- `modeltype` is an [`EnergyModel`](@extref EnergyModelsBase.EnergyModel) instance, based only
  the provided `type_of_model`.
"""
function setup_case_model(
    datafolder::String,
    type_of_model::Type{<:EnergyModel},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    casetype::AbstractInputCase;
    keep_tmp_files::Bool = false,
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

    # Create the EnergyModelsX case and model
    modeltype = get_modeltype(casedata)
    case = create_case(modeltype, casedata)
    m = create_model(case, modeltype)

    if keep_tmp_files == true
        return m, case, modeltype, merge_folder
    else
        rm(merge_folder; recursive = true)
        return m, case, modeltype
    end
end
function setup_case_model(
    datafolder::String,
    type_of_model::Type{<:EnergyModel},
    𝒯::TimeStructure,
    casetype::AbstractInputCase;
    keep_tmp_files::Bool = false,
)
    return setup_case_model(
        datafolder,
        type_of_model,
        𝒯,
        RefStoryline("Default"),
        casetype;
        keep_tmp_files,
    )
end

"""
    create_casedata(
        folder::String,
        type_of_model::Type{<:EnergyModel},
        𝒯::TimeStructure,
        storyline::AbstractStoryline,
        casetype::AbstractInputCase;
        keep_tmp_files = false,
    )

Create a [`CaseData`](@ref) object by merging input files from a default directory and a storyline-
specific directory.

# Arguments
- `folder::String` is the root directory containing the default and storyline-specific
  directories.
- `type_of_model::Type{<:EnergyModel}` is the type of the model to run, *e.g.*,
  [`OperationalModel`](@extref EnergyModelsBase.EnergyModel).
- `casename::String` is the name of the case description file (without the .yml extension).
- `𝒯::TimeStructure` is the chosen time structure.
- `storyline::AbstractStoryline` is the storyline object.
- `casetype::AbstractInputCase` is the type of the case object.

# Optional Arguments
- `keep_tmp_files::Bool` = false: whether to store the merged file in a temporary or a
  permanent directory.

# Returns
- `casedata` is a [`CaseData`](@ref) object containing the case data correspondiong to the
  merged data of default and the storyline.
- `merge_dir` is the path to the directory where the merged files are stored.
"""
function create_casedata(
    folder::String,
    type_of_model::Type{<:EnergyModel},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    casetype::AbstractInputCase;
    keep_tmp_files::Bool = false,
)
    if keep_tmp_files
        merge_dir = joinpath(
            folder,
            "merged",
            "$(String(nameof(typeof(casetype))))_$(name(storyline))",
        )
        if !isdir(merge_dir)
            mkpath(merge_dir)
        end
    else
        merge_dir = mktempdir(folder; prefix = "emx_", cleanup = true)
    end

    if name(storyline) != "Default"
        merge_inputs_storyline(
            file_names(casetype),
            folder,
            merge_dir,
            "$(name(casetype))",
            storyline,
            casetype,
        )
    else
        for file ∈ file_names(casetype)
            filename = file * ".yml"
            cp(
                joinpath(folder, "Default", filename),
                joinpath(merge_dir, filename);
                force = true,
            )
        end
    end
    # Merge the individual files into a single file for the applicaiton of merge keys
    merge_case(merge_dir, casetype, storyline)
    merged_data = YAML.load_file(joinpath(merge_dir, name(casetype) * "_merged.yml"))

    # Create the individual fields of `CaseData`
    𝒫 = create_resources(merge_dir, storyline, 𝒯, casetype)
    modeltype = create_modeltype(type_of_model, merge_dir, 𝒫, 𝒯, storyline)
    case_desc = create_casedesc(merged_data, casetype, storyline)

    # Create the `CaseData` instance
    casedata = CaseData(
        casetype,
        storyline,
        case_desc,
        𝒯,
        𝒫,
        modeltype,
        AbstractExtraCaseData[],
    )

    return casedata, merge_dir
end

"""
    create_casedesc(data::Dict, casetype::AbstractInputCase, storyline::AbstractStoryline)
    create_casedesc(data::Dict)

Returns a [`AbstractCaseDesc`](@ref) based on the loaded merged case file, loaded in `data`
and the storyline.
The default behavior returns a [`CaseDesc`](@ref) utilizing the stored values of the keys
`"techs"` and '"links"' (if present) to return a [`CaseDesc`](@ref).

If the input is limited to a dictionary, it utilizes the default behavior

# Arguments
- `data::Dict` is the data loaded from the merged YAML file.
- `casetype::AbstractInputCase` is the input case.
- `storyline` is the storyline object.
"""
create_casedesc(data::Dict, casetype::AbstractInputCase, storyline::AbstractStoryline) =
    create_casedesc(data)
function create_casedesc(data::Dict)
    return CaseDesc(
        copy(data["techs"]),
        ("links" ∈ keys(data) ? copy(data["links"]) : Dict()),
    )
end

"""
    create_extradatas(element, nodetype, modeltype::EnergyModel, case)

The function is used to create the empty extra data array of a element and filling it with the
correct data when using additional packages.
"""
function create_extradatas(element, elementtype, modeltype::EnergyModel, casedata)
    extra_data = Data[]
    if "additional_data" ∈ keys(element) && !isnothing(element["additional_data"])
        for key ∈ element["additional_data"]
            if key ∈ keys(EXTRADATA_MAP)
                extra_data = create_single_extradata(
                    extra_data,
                    casedata,
                    element,
                    elementtype,
                    modeltype,
                    EXTRADATA_MAP[key],
                    case(casedata),
                )
            else
                @warn(
                    "The datatype for $(key) is missing from `EXTRADATA_MAP`" *
                    "It is hence not included",
                )
            end
        end
    end
    return extra_data
end

"""
    create_resources(folder, storyline::AbstractStoryline)

This function reads the products to be used in the case from the file `resources.yml`
contained in a subfolder of the given folder. It first checks for a subfolder of the
same name as the storyline, then checks in the default subfolder.
"""
function create_resources(folder, storyline::AbstractStoryline, 𝒯, casetype)
    data = YAML.load_file(joinpath(folder, "resources.yml"))

    𝒫 = Resource[]
    for (id, res) ∈ pairs(data)
        push!(
            𝒫,
            create_single_resource(
                RESOURCE_MAP[res["type"]],
                res,
                id,
                𝒯,
                storyline,
                casetype,
            ),
        )
    end

    return 𝒫
end

"""
    create_modeltype(type::Type{OperationalModel}, folder, 𝒫, 𝒯, storyline::AbstractStoryline)

Creates and returns the [`EnergyModel`](@extref EnergyModelsBase.EnergyModel) instance for
the energy model.

# Arguments
- `type::Type{<:EnergyModel}`: The type of the model to be created.
- `folder`: The directory where the YAML file is located.
- `𝒫`: The resources.
- `𝒯::TimeStructure` is the chosen time structure for the model.
- `storyline::AbstractStoryline` is the storyline object.
"""
function create_modeltype(
    type::Type{OperationalModel},
    folder,
    𝒫,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    # Read the global data and create the modeltype
    data = YAML.load_file(joinpath(folder, "global_data.yml"))
    return OperationalModel(
        resource_dict(Dict(data["emission_limit"]), 𝒫, 𝒯),
        resource_dict(Dict(data["emission_price"]), 𝒫, 𝒯),
        match_resource("CO2", 𝒫),
    )
end

"""
    create_nodes(casedata, modeltype::EnergyModel)

This function creates nodes based on the casedata read from the merged input file.
"""
function create_nodes(casedata, modeltype::EnergyModel)
    𝒩 = EMB.Node[]

    for (id, tech) ∈ get_nodes(casedata)
        push!(
            𝒩,
            create_single_node(
                NODE_MAP[tech["type"]],
                casedata,
                tech,
                id,
                storyline(casedata),
                modeltype,
                case(casedata),
            ),
        )
    end
    if isempty(filter(n -> isa(n, Availability), 𝒩))
        push!(
            𝒩,
            GenAvailability("Availability", get_products(casedata)),
        )
    end
    return 𝒩
end

"""
    create_links(𝒩::Vector{<:EMB.Node}, casedesc, casedata, modeltype)

This function creates links between all the given nodes in 𝒩 and the availability node.
"""
function create_links(𝒩::Vector{<:EMB.Node}, casedesc, casedata, modeltype)
    ℒ = Link[]
    𝒩ᵈⁱʳᵉᶜᵗ = EMB.Node[]

    if !isempty(get_links(casedesc))
        for (_, link) ∈ get_links(casedesc)
            from = match_node(link["from"], 𝒩)
            to = match_node(link["to"], 𝒩)
            append!(
                ℒ,
                create_single_link(
                    from,
                    to,
                    LINK_MAP[link["type"]],
                    casedata,
                    link,
                    LINK_MAP[link["formulation"]],
                    modeltype,
                    case(casedata),
                ),
            )
            append!(𝒩ᵈⁱʳᵉᶜᵗ, [from, to])
        end
    end

    avail = filter(n -> isa(n, Availability), 𝒩)[1]
    remaining_nodes = setdiff(𝒩, unique(vcat(𝒩ᵈⁱʳᵉᶜᵗ, EMB.Node[avail])))
    for node ∈ remaining_nodes
        append!(ℒ, create_single_link(node, avail, case(casedata)))
        append!(ℒ, create_single_link(avail, node, case(casedata)))
    end

    return ℒ
end

"""
    create_case(modeltype::EnergyModel, casedata::CaseData)

Returns an instance of [`Case`](@extref EnergyModelsBase.Case) which can be used for a model
in `EnergyModelsX`.

The default approach creates a standard `EnergyModelsBase` case type, that is with `Node`same
and `Link`s. The function can be extended through the model type.
"""
function create_case(modeltype::EnergyModel, casedata::CaseData)
    # Create (or extract) the individual entries for the `Case` type
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)
    𝒩 = create_nodes(casedata, modeltype)
    ℒ = create_links(𝒩, case_desc(casedata), casedata, modeltype)

    return Case(𝒯, 𝒫, [𝒩, ℒ])
end
