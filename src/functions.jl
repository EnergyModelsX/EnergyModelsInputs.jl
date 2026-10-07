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

Returns an [`ElementCaseDesc`](@ref) based on the loaded merged case file, loaded in `data`
and the storyline. The [`ElementCaseDesc`](@ref) includes an element description for each
key in [`element_names`](@ref) that is present in `data`. The element descriptions are
created through the function [`create_element_desc`](@ref).

!!! warning "Deprecated"
    The method `create_casedesc(data::Dict)` is deprecated and will be removed in the next
    breaking release. It returns a legacy [`CaseDesc`](@ref) or [`FVCaseDesc`](@ref)
    utilizing the stored values of the keys `"techs"`, `"links"` (if present), and
    `"future_values"` (if present).

# Arguments
- `data::Dict` is the data loaded from the merged YAML file.
- `casetype::AbstractInputCase` is the input case.
- `storyline` is the storyline object.
"""
function create_casedesc(
    data::Dict,
    casetype::AbstractInputCase,
    storyline::AbstractStoryline,
)
    desc_types = unique(
        ELEMENTDESC_MAP[key] for key ∈ element_names(casetype) if haskey(data, key)
    )
    elements = AbstractElementDesc[
        create_element_desc(desc_type, data, casetype, storyline) for
        desc_type ∈ desc_types
    ]
    return ElementCaseDesc(elements)
end
function create_casedesc(data::Dict)
    Base.depwarn(
        "`create_casedesc(data::Dict)` is deprecated. Use `create_casedesc(data, " *
        "casetype, storyline)` returning an `ElementCaseDesc` instead.",
        :create_casedesc,
    )
    data_techs = copy(data["techs"])
    data_links = haskey(data, "links") ? copy(data["links"]) : Dict()

    if haskey(data, "future_values")
        return FVCaseDesc(data_techs, data_links, copy(data["future_values"]))
    else
        return CaseDesc(data_techs, data_links)
    end
end

"""
    create_element_desc(
        desc_type::Type{NodeLinkDesc},
        data::Dict,
        casetype::AbstractInputCase,
        storyline::AbstractStoryline,
    )

Returns an element description of type `desc_type` based on the loaded merged case file,
loaded in `data`. The function receives the complete merged case file so that an element
description can combine several top-level collections.

The default method creates a [`NodeLinkDesc`](@ref) from the keys `"techs"` and `"links"`.
New [`AbstractElementDesc`](@ref) types require a new method.

## Arguments
- `desc_type::Type{<:AbstractElementDesc}` is the type of the element description.
- `data::Dict` is the data loaded from the merged YAML file.
- `casetype::AbstractInputCase` is the input case.
- `storyline::AbstractStoryline` is the storyline object.
"""
create_element_desc(
    desc_type::Type{NodeLinkDesc},
    data::Dict,
    casetype::AbstractInputCase,
    storyline::AbstractStoryline,
) = NodeLinkDesc(data)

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

The function creates the elements of all element descriptions of the
[`ElementCaseDesc`](@ref) through the function [`create_elements`](@ref). The element
descriptions are created in their order within the [`ElementCaseDesc`](@ref), see
[`element_order`](@ref). An element description is postponed until all `AbstractElement`
types returned by [`requires`](@ref) are created. The couplings of the
[`Case`](@extref EnergyModelsBase.Case) are the unique couplings returned by the individual
element descriptions.

The function can be extended through the model type.

!!! warning "Errors"
    The function throws an error if
    - the requirements of an element description are not satisfied by any other element
      description or
    - two element descriptions create vectors of the same `AbstractElement` supertype.
"""
function create_case(casedata::AbstractCaseData, modeltype::EnergyModel)
    # Create (or extract) the individual entries for the `Case` type
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)
    𝒳ᵛᵉᶜ = Vector[]
    couplings = Vector{Function}[]

    # Create the elements once the required elements are created
    has_elements(el_type) = any(isa(𝒳, Vector{<:el_type}) for 𝒳 ∈ 𝒳ᵛᵉᶜ)
    pending = copy(get_element_desc(case_desc(casedata)))
    while !isempty(pending)
        idx = findfirst(desc -> all(has_elements, requires(typeof(desc))), pending)
        if isnothing(idx)
            desc = first(pending)
            el_types = filter(!has_elements, collect(requires(typeof(desc))))
            error(
                "The element description `$(nameof(typeof(desc)))` requires elements of " *
                "the type(s) `$(join(el_types, "`, `"))`, but no element description " *
                "creates them. Please check that your case file includes the " *
                "corresponding collection.",
            )
        end
        desc = popat!(pending, idx)
        𝒳ᵛᵉᶜⁿᵉʷ, couplingsⁿᵉʷ = create_elements(desc, 𝒳ᵛᵉᶜ, casedata, modeltype)

        # Check that the new elements are not of an already existing supertype
        for 𝒳ⁿᵉʷ ∈ 𝒳ᵛᵉᶜⁿᵉʷ, 𝒳 ∈ 𝒳ᵛᵉᶜ
            if eltype(𝒳ⁿᵉʷ) <: eltype(𝒳) || eltype(𝒳) <: eltype(𝒳ⁿᵉʷ)
                error(
                    "The element description `$(nameof(typeof(desc)))` creates a vector " *
                    "of `$(eltype(𝒳ⁿᵉʷ))`, but the case already includes a vector of " *
                    "`$(eltype(𝒳))`. The elements of a given supertype must be created " *
                    "by a single element description.",
                )
            end
        end
        append!(𝒳ᵛᵉᶜ, 𝒳ᵛᵉᶜⁿᵉʷ)
        append!(couplings, couplingsⁿᵉʷ)
    end

    return Case(𝒯, 𝒫, 𝒳ᵛᵉᶜ, unique(couplings))
end

"""
    create_case(casedata::CaseData{<:Union{CaseDesc,FVCaseDesc}}, modeltype::EnergyModel)

Returns an instance of [`Case`](@extref EnergyModelsBase.Case) for the legacy case
descriptions [`CaseDesc`](@ref) and [`FVCaseDesc`](@ref). The case description is converted
to an [`ElementCaseDesc`](@ref) with a [`NodeLinkDesc`](@ref).

Future values of an [`FVCaseDesc`](@ref) are only included if `EnergyModelsRecedingHorizon`
is loaded.

!!! warning "Deprecated"
    The method is deprecated and will be removed in the next breaking release. Methods
    dispatching on the legacy case descriptions should be changed to dispatch on
    `CaseData{ElementCaseDesc}` or to [`create_elements`](@ref).
"""
function create_case(
    casedata::CaseData{<:Union{CaseDesc,FVCaseDesc}},
    modeltype::EnergyModel,
)
    Base.depwarn(
        "`CaseDesc` and `FVCaseDesc` are deprecated. Use an `ElementCaseDesc` instead.",
        :create_case,
    )
    desc = case_desc(casedata)
    elements = AbstractElementDesc[NodeLinkDesc(get_nodes(desc), get_links(desc))]
    return create_case(CaseData(casedata, ElementCaseDesc(elements)), modeltype)
end

"""
    create_elements(
        desc::NodeLinkDesc,
        𝒳ᵛᵉᶜ::Vector{Vector},
        casedata::AbstractCaseData,
        modeltype::EnergyModel,
    )

Returns the vectors of `AbstractElement`s and the couplings of the element description
`desc`. New [`AbstractElementDesc`](@ref) types require a new method.

The method for a [`NodeLinkDesc`](@ref) returns the vectors of nodes `𝒩` and links `ℒ`,
including the [`Availability`](@extref EnergyModelsBase.Availability) node, if required,
and the coupling `[get_nodes, get_links]`.

## Arguments
- `desc::AbstractElementDesc` is the element description.
- `𝒳ᵛᵉᶜ::Vector{Vector}` is the vector of all element vectors created so far. It always
  includes the element types returned by [`requires`](@ref).
- `casedata::AbstractCaseData` is the case data.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.

## Returns
- `𝒳ᵛᵉᶜⁿᵉʷ::Vector{Vector}` is the vector of the new element vectors.
- `couplings::Vector{Vector{Function}}` is the vector of the couplings of the new elements.
"""
function create_elements(
    desc::NodeLinkDesc,
    𝒳ᵛᵉᶜ::Vector{Vector},
    casedata::AbstractCaseData,
    modeltype::EnergyModel,
)
    𝒩, ℒ = create_node_links("", casedata, desc, nothing, modeltype)
    return Vector[𝒩, ℒ], Vector{Function}[[get_nodes, get_links]]
end

"""
    create_node_links(
        prefix::String,
        casedata::AbstractCaseData,
        modeltype::EnergyModel,
    )
    create_node_links(
        prefix::String,
        casedata::AbstractCaseData,
        casedesc::Union{AbstractCaseDesc,AbstractElementDesc},
        modeltype::EnergyModel,
    )
    create_node_links(
        prefix::String,
        casedata::AbstractCaseData,
        casedesc::Union{AbstractCaseDesc,AbstractElementDesc},
        parent::Union{Nothing,AbstractElementDesc},
        modeltype::EnergyModel,
    )

Returns the complete set of nodes `𝒩` and links `ℒ` for the given case data `casedata`.

The `parent` is the element description containing the nodes and links, *e.g.*, an area. It
is used for dispatching on the creation of the
[`Availability`](@extref EnergyModelsBase.Availability) node in
[`create_availability_links`](@ref). It is `nothing` if not specified.

If several `Availability` nodes are specified, only the first is connected to the nodes
without specified links, with a warning if there are such nodes.
"""
create_node_links(prefix::String, casedata::AbstractCaseData, modeltype::EnergyModel) =
    create_node_links(prefix, casedata, case_desc(casedata), modeltype)
create_node_links(
    prefix::String,
    casedata::AbstractCaseData,
    casedesc::Union{AbstractCaseDesc,AbstractElementDesc},
    modeltype::EnergyModel,
) = create_node_links(prefix, casedata, casedesc, nothing, modeltype)
function create_node_links(
    prefix::String,
    casedata::AbstractCaseData,
    casedesc::Union{AbstractCaseDesc,AbstractElementDesc},
    parent::Union{Nothing,AbstractElementDesc},
    modeltype::EnergyModel,
)
    # Create the nodes and the direct links
    𝒩 = create_nodes(prefix, casedata, casedesc, modeltype)
    ℒᵈⁱʳ, 𝒩ᵈⁱʳ, 𝒫ᵈⁱʳ = create_links(𝒩, casedata, casedesc, modeltype; prefix)

    # Add the availability node, if necessary
    n_av = filter(n -> isa(n, Availability), 𝒩)
    𝒩ᵃᵛ = setdiff(𝒩, vcat(𝒩ᵈⁱʳ, n_av))
    if isempty(n_av)
        𝒩, ℒᵃᵛ = create_availability_links(prefix, casedata, parent, 𝒩, 𝒩ᵃᵛ, 𝒫ᵈⁱʳ)
    elseif !isempty(𝒩ᵃᵛ)
        length(n_av) > 1 && @warn(
            "Several `Availability` nodes are specified (" *
            join(["`$(n.id)`" for n ∈ n_av], ", ") * "). Only the node `$(n_av[1].id)` " *
            "is connected to the nodes without specified links.",
        )
        𝒩, ℒᵃᵛ = create_availability_links(𝒩, 𝒩ᵃᵛ, n_av[1])
    else
        ℒᵃᵛ = Link[]
    end
    ℒ = vcat(ℒᵈⁱʳ, ℒᵃᵛ)
    return 𝒩, ℒ
end

"""
    create_availability_links(
        prefix::String,
        casedata::AbstractCaseData,
        parent::Union{Nothing,AbstractElementDesc},
        𝒩::Vector{<:EMB.Node},
        𝒩ᵃᵛ::Vector{<:EMB.Node},
        𝒫ᵈⁱʳ::Vector{<:Resource},
    )
    create_availability_links(
        prefix::String,
        casedata::CaseData,
        𝒩::Vector{<:EMB.Node},
        𝒩ᵃᵛ::Vector{<:EMB.Node},
        𝒫ᵈⁱʳ::Vector{<:Resource},
    )
    create_availability_links(
        𝒩::Vector{<:EMB.Node},
        𝒩ᵃᵛ::Vector{<:EMB.Node},
        n_av::Availability,
    )

Returns the complete set of nodes `𝒩` and the links between the
[`Availability`](@extref EnergyModelsBase.Availability) node to `Node`s without specified
`Link`s.

If no [`Availability`](@extref EnergyModelsBase.Availability) node is specified in the input
data, it creates a [`GenAvailability`](@extref EnergyModelsBase.GenAvailability) with the
resources required based on the specified links. The method with the argument `parent`
allows for dispatching on the element description containing the nodes. Its default method
calls the method without `parent`.
"""
create_availability_links(
    prefix::String,
    casedata::AbstractCaseData,
    parent::Union{Nothing,AbstractElementDesc},
    𝒩::Vector{<:EMB.Node},
    𝒩ᵃᵛ::Vector{<:EMB.Node},
    𝒫ᵈⁱʳ::Vector{<:Resource},
) = create_availability_links(prefix, casedata, 𝒩, 𝒩ᵃᵛ, 𝒫ᵈⁱʳ)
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
