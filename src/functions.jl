"""
    create_model(type_of_model,casetype,casename,datafolder,T,storyline)

The function is used to create an instance of the model (case creation including data reading,
model creation and optimization) using the given modeltype, optimizer, casetype, casedata, casename, timestructure, and name
of the folder containing the input data.
The outpouts are the model and case instances.
Set keep_tmp_files to true to save the merged input files. The path to that folder is then given as an additional output.
"""
function create_model(
    datafolder,
    type_of_model,
    casename,
    T,
    storyline,
    casetype::AbstractCase;
    keep_tmp_files = false,
)
    modeltype, casedata, merge_folder = create_casedata(
        datafolder,
        type_of_model,
        casename,
        T,
        storyline,
        casetype;
        keep_tmp_files,
    )

    case = create_case(modeltype, casedata)

    m = EMB.create_model(case, modeltype)

    if keep_tmp_files == true
        return m, case, merge_folder
    else
        rm(merge_folder; recursive = true)
        return m, case
    end
end

create_model(datafolder, type_of_model, casename, T, casetype; keep_tmp_files = false) =
    create_model(
        datafolder,
        type_of_model,
        casename,
        T,
        RefStoryline("Default"),
        casetype;
        keep_tmp_files,
    )

"""
    create_case(modeltype::EnergyModel, casedata)

The function is used to create an instance of the case to be run using the given modeltype and
casedata containing the input data.
The case returned contains the nodes, links products, timestructure and global data
(and can contain more depending on the package used (e.g.: Areas with EnergyModelsGeography))
"""
function create_case(modeltype, casedata)
    # Define the different resources
    𝒫 = products(casedata)
    𝒩 = create_nodes(casedata, modeltype)
    ℒ = create_links(𝒩, case_desc(casedata), casedata, modeltype)
    model_data = global_data(casedata)

    case = Dict(
        :nodes => 𝒩,
        :links => ℒ,
        :products => 𝒫,
        :T => time_structure(casedata),
        :global_data => model_data,
    )

    return case
end

"""
    create_extradatas(node, nodetype, modeltype::EnergyModel, case)

The function is used to create the empty extra data array of a node and filling it with the
correct data when using additional packages.
"""
function create_extradatas(node, nodetype, modeltype::EnergyModel, casedata)
    extra_data = Data[]
    if "data" ∈ keys(node) && !isnothing(node["data"])
        for key ∈ node["data"]
            if key ∈ keys(EXTRADATA_MAP)
                extra_data = create_single_extradata(
                    extra_data,
                    casedata,
                    node,
                    nodetype,
                    modeltype,
                    EXTRADATA_MAP[key],
                    case(casedata),
                )
            else
                print(
                    "Warning, the datatype for $(key) is missing from the DataTypes mapping",
                )
            end
        end
    end
    return extra_data
end

"""
    create_resources(folder, storyline::AbstractStoryline)

This function read the products to be used in the case from the file `resources.yml`
contained in a subfolder of the given folder. It first checks for a subfolder of the
same name as the storyline, then checks in the default subfolder.
"""
function create_resources(folder, storyline::AbstractStoryline)
    data = YAML.load_file(joinpath(folder, "resources.yml"))

    𝒫 = Resource[]
    for (k, v) ∈ pairs(data)
        if v["type"] == "ResourceEmit"
            push!(𝒫, ResourceEmit(k, v["CO2Int"]))
        elseif v["type"] == "ResourceCarrier"
            push!(𝒫, ResourceCarrier(k, v["CO2Int"]))
        end
    end

    return 𝒫
end

"""
    create_links(nodes, casedesc, casedata, modeltype)

This function creates links between all the given nodes and the availability node.
"""
function create_links(nodes, casedesc, casedata, modeltype)
    new_links = Link[]
    linked_nodes = EMB.Node[]

    if !isempty(links(casedesc))
        for (id_link, link) ∈ links(casedesc)
            from = to_node(link["from"], nodes)
            to = to_node(link["to"], nodes)
            append!(
                new_links,
                create_single_link(
                    LINK_MAP[link["type"]],
                    from,
                    to,
                    LINK_MAP[link["formulation"]],
                    case(casedata),
                ),
            )
            append!(linked_nodes, [from, to])
        end
    end

    remaining_nodes = setdiff(nodes[2:end], linked_nodes)
    for node ∈ remaining_nodes
        append!(new_links, create_single_link(Direct, node, nodes, Linear, case(casedata)))
    end

    return new_links
end

"""
    create_globaldata(type_of_model, folder, 𝒫, T, storyline::AbstractStoryline)

Load global data from a YAML file in the specified folder and create a dictionary of data.

# Arguments
- `type_of_model`: The type of the model top be created
- `folder`: The directory where the YAML file is located.
- `𝒫`: The resources.
- `T`: The time profile.
- `storyline::AbstractStoryline`: The storyline object.

# Returns
- `all_dicts`: A dictionary containing the global data. The keys are the data keys from the YAML file and the values are either the data values (if they are numbers) or dictionaries mapping `ResourceEmit` to `TimeProfile` (if the data values are dictionaries).
"""
function create_globaldata(type_of_model, folder, 𝒫, T, storyline::AbstractStoryline)
    data = YAML.load_file(joinpath(folder, "global_data.yml"))

    all_dicts = Dict()
    for (dk, dv) ∈ data
        if typeof(dv) <: Number
            all_dicts[dk] = dv
        elseif isa(dv, Dict)
            all_dicts[dk] = Dict{ResourceEmit,TimeProfile}()
            for emit ∈ EnergyModelsBase.res_sub(𝒫, ResourceEmit)
                for (k, v) ∈ pairs(dv)
                    if k == emit.id
                        all_dicts[dk][emit] = time_profile(v, T)
                    end
                end
            end
        end
    end

    modeltype = create_modeltype_inst(type_of_model, all_dicts, 𝒫)

    return modeltype, all_dicts
end

function create_modeltype_inst(type_of_model::Type{OperationalModel}, data_dicts, 𝒫)
    CO2 = filter(x -> x.id == "CO2", 𝒫)[1]
    modeltype =
        OperationalModel(data_dicts["emission_limit"], data_dicts["emission_price"], CO2)
    return modeltype
end

"""
    create_nodes(casedata, modeltype::EnergyModel, 𝒫)

This function creates nodes based on the casedata read from the merged input file.
"""
function create_nodes(casedata, modeltype::EnergyModel)
    nodes = Array{EMB.Node}([
        GenAvailability("Availability", products(casedata), products(casedata)),
    ])

    for (id, tech) ∈ techs(casedata)
        push!(
            nodes,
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

    return nodes
end

"""
    create_casedesc(folder, name, storyline::AbstractStoryline)

This function read the files of the given name in the given folder subfolders to create the case description.
"""
function create_casedesc(folder, name, storyline::AbstractStoryline)
    data = YAML.load_file(joinpath(folder, "$(name).yml"))
    return CaseDesc(
        copy(data["techs"]),
        ("links" ∈ keys(data) ? copy(data["links"]) : Dict()),
    )
end

function create_casedesc(data)
    return CaseDesc(
        copy(data["techs"]),
        ("links" ∈ keys(data) ? copy(data["links"]) : Dict()),
    )
end

"""
    merge_case(folder, filename, storyline, casetype)

This function merges the given case file with the merged techs file (which contains the default techs).
The folder input is the root folder containing the data.
"""
function merge_case(folder, filename, storyline, casetype)
    open(joinpath(folder, "$(filename)_merged.yml"), "w") do file
        write(file, read(joinpath(folder, "techs.yml"), String))
        write(file, "\n")
        write(file, read(joinpath(folder, "$(filename).yml"), String))
    end
    # Load the merged file using YAML, this removes duplicate, keeping the data coming last
    merged_data = YAML.load_file(joinpath(folder, "$(filename)_merged.yml"))
    # save this cleaned data as a yml file
    YAML.write_file(joinpath(folder, "$(filename)_merged.yml"), merged_data)
    return
end

"""
    CEM.create_casedatageo(folder, storyline::CEM.AbstractStoryline, case_desc_file, casetype, T)

Create a `CaseData` object by merging input files from a default directory and a storyline-specific directory.

# Arguments
- `folder`: The root directory containing the default and storyline-specific directories.
- `type_of_model`: The type of the model to run, e.g. OperationalModel or InvestmentModel
- `case_desc_file`: The name of the case description file (without the .yml extension).
- `T`: The time profile.
- `storyline::CEM.AbstractStoryline`: The storyline object.
- `casetype`: The type of the case object.

# Optional Arguments
- `keep_tmp_files` = false: whether to store the merged file in a temporary or a permanent dir.

# Returns
- `casedata`: A `CaseData` object containing the case data correspondiong to the merged data of default and the storyline.
- `merge_dir`: The path to the directory where the merged files are stored.
"""
function create_casedata(
    folder,
    type_of_model,
    case_desc_file,
    T,
    storyline::AbstractStoryline,
    casetype;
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

    sheets = ["global_data", "resources", "techs", "case"]
    if storyline.name != "Default"
        merge_inputs_storyline(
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
    𝒫 = create_resources(merge_dir, storyline)

    merge_case(merge_dir, "$(case_desc_file)", storyline, casetype) # merge techs and case

    modeltype, global_data_dict =
        create_globaldata(type_of_model, merge_dir, 𝒫, T, storyline)
    casedata = CaseData(
        casetype,
        storyline,
        create_casedesc(merge_dir, "$(case_desc_file)_merged", storyline),
        T,
        𝒫,
        global_data_dict,
        AbstractExtraCaseData[],
    )

    return modeltype, casedata, merge_dir
end

"""
    merge_inputs_storyline(sheets, def_folder, merge_dir, storyline, casetype, casename)

Merge input files from a default directory and a storyline-specific directory into a new directory.

# Arguments
- `sheets`: A collection of sheet names to be processed.
- `folder`: The root directory containing the default and storyline-specific directories.
- `merge_dir`: The location of the merged data
- `casename`: The name of the case file.
- `storyline`: The storyline object.
- `casetype`: The type of the case object.
"""
function merge_inputs_storyline(sheets, folder, merge_dir, casename, storyline, casetype)
    config = YAML.load_file(joinpath(folder, "Default", "config.yml"))

    for sheet ∈ sheets
        filename = "$((sheet=="case" ? casename : sheet)).yml"
        if config[sheet] == "deep"
            if isfile(joinpath(folder, name(storyline), filename))
                merge_yaml_deep(
                    joinpath(folder, "Default", filename),
                    joinpath(folder, name(storyline), filename),
                    joinpath(merge_dir, filename),
                )
            else
                cp(
                    joinpath(folder, "Default", filename),
                    joinpath(merge_dir, filename);
                    force = true,
                )
            end
        elseif config[sheet] == "normal"
            if isfile(joinpath(folder, name(storyline), filename))
                merge_yaml(
                    joinpath(folder, "Default", filename),
                    joinpath(folder, name(storyline), filename),
                    joinpath(merge_dir, filename),
                )
            else
                cp(
                    joinpath(folder, "Default", filename),
                    joinpath(merge_dir, filename);
                    force = true,
                )
            end
        end
    end

    return
end
