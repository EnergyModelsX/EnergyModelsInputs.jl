function INP.setup_case_model(
    datafolder::String,
    type_of_model::Type{<:EnergyModel},
    casename::String,
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
    casetype::INP.AbstractGeoCase;
    keep_tmp_files = false,
)
    modeltype, casedata, merge_folder = INP.create_casedata(
        datafolder,
        type_of_model,
        casename,
        𝒯,
        storyline,
        casetype;
        keep_tmp_files,
    )

    case = INP.create_case(modeltype, casedata)

    m = EMG.create_model(case, modeltype)

    if keep_tmp_files == true
        return m, case, merge_folder
    else
        rm(merge_folder; recursive = true)
        return m, case
    end
end

function INP.create_case(modeltype, casedata::CaseDataGeo)

    # Define the different resources
    𝒫 = get_products(casedata)
    𝒜, 𝒩, ℒ = create_areas_nodes_links(casedata, modeltype)
    ℳ = create_transmission_modes(casedata, modeltype, 𝒜)
    transmission = create_transmissions(casedata, 𝒜, ℳ, modeltype)

    case = Dict(
        :areas => 𝒜,
        :transmission => transmission,
        :nodes => 𝒩,
        :links => ℒ,
        :products => 𝒫,
        :T => get_time_struct(casedata),
        :global_data => modeltype,
    )

    return case
end

"""
    create_transmission_modes(casedata, modeltype::EnergyModel, 𝒜)

The function reads the transmisison modes from transmission_modes.yml in the given folder
and subfolder and creates the julia object from `jl`.
"""
function create_transmission_modes(casedata, modeltype::EnergyModel, 𝒜)
    transmission_modes = TransmissionMode[]
    for (id_t, t) ∈ get_transmissions(casedata)
        for (id_tm, tm) ∈ deepcopy(t["modes"])
            push!(
                transmission_modes,
                create_single_transmission_mode(
                    TRANSMODE_MAP[tm["type"]],
                    casedata,
                    "$(tm["name"])_$(t["from"])_$(t["to"])",
                    tm,
                    t,
                    𝒜,
                    INP.storyline(casedata),
                    modeltype,
                    INP.case(casedata),
                ),
            )
        end
    end

    return transmission_modes
end

"""
    create_areas_nodes_links(folder,casedata,modeltype::EnergyModel)

The function creates all the areas (𝒜), nodes (𝒩), and links (ℒ) as described in `GeoCaseDesc`.
"""
function create_areas_nodes_links(casedata, modeltype::EnergyModel)
    𝒩 = EMB.Node[]
    ℒ = EMB.Link[]
    𝒜 = Area[]

    for (area_name, area_data) ∈ get_areas(casedata)
        sub_nodes = INP.create_nodes(area_name, casedata, area_data, modeltype)
        avail = filter(n -> isa(n, Availability), sub_nodes)[1]
        sub_links =
            INP.create_links(sub_nodes, INP.create_casedesc(area_data), casedata, modeltype)
        push!(
            𝒜,
            create_single_area(
                AREA_MAP[area_data["type"]],
                casedata,
                ("id" ∈ keys(area_data) ? area_data["id"] : area_name),
                ("name" ∈ keys(area_data) ? area_data["name"] : area_name),
                area_data,
                avail,
                INP.storyline(casedata),
                modeltype,
                INP.case(casedata),
            ),
        )
        append!(𝒩, sub_nodes)
        append!(ℒ, sub_links)
    end

    return 𝒜, 𝒩, ℒ
end

""""
    create_nodes(i, casedata, data_def, data, default_data, modeltype::EnergyModel, 𝒫)

The function handles the creation of the nodes for a given area i based on the input data given.
"""
function INP.create_nodes(i, casedata::CaseDataGeo, data, modeltype::EnergyModel)
    𝒩 = EMB.Node[]

    for (id, tech) ∈ data["techs"]
        push!(
            𝒩,
            INP.create_single_node(
                INP.NODE_MAP[tech["type"]],
                casedata,
                tech,
                "$(i)_$(id)",
                INP.storyline(casedata),
                modeltype,
                INP.case(casedata),
            ),
        )
    end

    if isempty(filter(n -> isa(n, Availability), 𝒩))
        push!(
            𝒩,
            GeoAvailability("$(i)_GeoAvailability", get_products(casedata)),
        )
    end

    return 𝒩
end

"""
    create_transmissions(casedata, areas, transmission_modes, modeltype::EnergyModel)

The function handles the creation of the transmission based on the case description and
transmission modes.
"""
function create_transmissions(casedata, areas, transmission_modes, modeltype::EnergyModel)
    ℒᵗʳᵃⁿˢ = Transmission[]
    for (id_t, t) ∈ get_transmissions(casedata)
        push!(
            ℒᵗʳᵃⁿˢ,
            Transmission(
                match_area(t["from"], areas),
                match_area(t["to"], areas),
                [
                    match_mode("$(v["name"])_$(t["from"])_$(t["to"])", transmission_modes)
                    for
                    (k, v) ∈ t["modes"]
                ],
            ),
        )
    end

    return ℒᵗʳᵃⁿˢ
end

"""
    create_geocasedesc(folder, name, storyline::AbstractStoryline)

Load geographic case description data from a YAML file and create a `GeoCaseDesc` object.

# Arguments
- `folder`: The directory where the YAML file is located.
- `name`: The name of the YAML case file (without the .yml extension).
- `storyline::AbstractStoryline`: The storyline object.

# Returns
- A `GeoCaseDesc` object containing the 'Areas' and 'Transmissions' data from the YAML file.
"""
function create_geocasedesc(folder, name, storyline::AbstractStoryline)
    data = YAML.load_file(joinpath(folder, "$(name).yml"))

    return GeoCaseDesc(copy(data["Areas"]), copy(data["Transmissions"]))
end

"""
    merge_case_geo(folder, storyline, casetype, filename)

Merge case, technology, regions and transmission modes data from multiple YAML files into
a single YAML file. This funxction is similar to `merge_case` but is used in the context of
geographic case description.

# Arguments
- `folder`: The directory where the YAML files are located.
- `filename`: The name of the case YAML file to be created.
- `storyline`: The storyline object.
- `casetype`: The type of the case object.

# Returns
- This function does not return a value. It writes the merged data to a YAML file in the
  specified folder.
"""
function merge_case_geo(folder, filename, storyline, casetype)
    open(joinpath(folder, "$(filename)_merged.yml"), "w") do file
        write(file, read(joinpath(folder, "techs.yml"), String))
        write(file, "\n")
        write(file, read(joinpath(folder, "regions.yml"), String))
        write(file, "\n")
        write(file, read(joinpath(folder, "transmission_modes.yml"), String))
        write(file, "\n")
        return write(file, read(joinpath(folder, "$(filename).yml"), String))
    end
    # Load the merged file using YAML, this removes duplicate, keeping the data coming last
    disable_logging(Error)
    merged_data = YAML.load_file(joinpath(folder, "$(filename)_merged.yml"))
    disable_logging(Debug)

    # save this cleaned data as a yml file
    YAML.write_file(joinpath(folder, "$(filename)_merged.yml"), merged_data)
    return
end

"""
    INP.create_casedatageo(folder, storyline::AbstractStoryline, case_desc_file, casetype, 𝒯)

Create a `CaseDataGeo` object by merging input files from a default directory and a
storyline-specific directory.

# Arguments
- `folder`: The root directory containing the default and storyline-specific directories.
- `type_of_model`: The type of the model to run, e.g. OperationalModel or InvestmentModel
- `case_desc_file`: The name of the case description file (without the .yml extension).
- `𝒯`: The time profile.
- `storyline::AbstractStoryline`: The storyline object.
- `casetype`: The type of the case object.

# Optional Arguments
- `keep_tmp_files` = false: whether to store the merged file in a temporary or a permanent
  directory.

# Returns
- `casedata`: A `CaseDataGeo` object containing the case data correspondiong to the merged
  data of default and the storyline.
- `merge_dir`: The path to the directory where the merged files are stored.
"""
function INP.create_casedata(
    folder,
    type_of_model,
    case_desc_file,
    𝒯,
    storyline::AbstractStoryline,
    casetype::INP.AbstractGeoCase;
    keep_tmp_files = false,
)
    if keep_tmp_files
        merge_dir = joinpath(
            folder,
            "Merged",
            "$(String(nameof(typeof(casetype))))_$(name(storyline))",
        )
        if !isdir(merge_dir)
            mkpath(merge_dir)
        end
    else
        merge_dir = mktempdir(folder; prefix = "emx_", cleanup = true)
    end

    sheets = ["global_data", "resources", "techs", "regions", "transmission_modes", "case"]
    if storyline.name != "Default"
        INP.merge_inputs_storyline(
            sheets,
            folder,
            merge_dir,
            "$(case_desc_file)",
            storyline,
            casetype,
        )
    else
        for sheet ∈ sheets
            filename = "$((sheet=="case" ? case_desc_file : sheet)).yml"
            cp(
                joinpath(folder, "Default", filename),
                joinpath(merge_dir, filename);
                force = true,
            )
        end
    end

    𝒫 = create_resources(merge_dir, storyline, 𝒯, casetype)
    modeltype = INP.create_modeltype(type_of_model, merge_dir, 𝒫, 𝒯, storyline)

    merge_case_geo(merge_dir, "$(case_desc_file)", storyline, casetype)
    casedata = CaseDataGeo(
        casetype,
        storyline,
        create_geocasedesc(merge_dir, "$(case_desc_file)_merged", storyline),
        𝒯,
        𝒫,
        modeltype,
        INP.AbstractExtraCaseData[],
    )

    return modeltype, casedata, merge_dir
end
