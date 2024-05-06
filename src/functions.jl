
"""
    run_model(model, optimizer, folder, casedata)

The function is used to run an instance of the model (case creation including data reading,
model creation and optimization) using the given modeltype, optimizer, casedata, and name
of the folder containing the input data.
"""
function run_model(model, optimizer, folder, casedata)
    case = create_case(model, folder, casedata)

    m = create_model(case, model)

    set_optimizer(m, optimizer)
    optimize!(m)
    return m, case
end

"""
    create_case(modeltype::EnergyModel, folder, casedata)

The function is used to create an instance of the case to be run using the given modeltype,
casedata and name of the folder containing the input data.
The case returned contains the nodes, links products, timestructure and global data
(and can contain more depending on the package used (e.g.: Areas with EnergyModelsGeography))
"""
function create_case(modeltype, folder, casedata)
    # Define the different resources
    𝒫 = create_resources(folder, storyline(casedata))
    𝒩 = create_nodes(folder, casedata, modeltype, 𝒫)
    ℒ = create_links(𝒩)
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
    create_extradatas(node, nodetype, modeltype::EnergyModel, T)

The function is used to create the empty extra data array of a node and filling it with the
correct data when using additional packages.
"""
function create_extradatas(node, nodetype, modeltype::EnergyModel, T, 𝒫)
    extra_data = Data[]
    if "Data" ∈ keys(node) && !isnothing(node["Data"])
        for (key, val) ∈ pairs(node["Data"])
            if key ∈ keys(EXTRADATA_MAP)
                extra_data = create_single_extradata(
                    extra_data,
                    val,
                    nodetype,
                    modeltype,
                    T,
                    𝒫,
                    EXTRADATA_MAP[key],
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

This function read the products to be used in the case from the file `Resources.yml`
contained in a subfolder of the given folder. It first checks for a subfolder of the
same name as the storyline, then checks in the default subfolder.
"""
function create_resources(folder, storyline::AbstractStoryline)
    data = YAML.load_file(joinpath(folder, "Resources.yml"))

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
    create_links(nodes)

This function creates links between all the given nodes and the availability node.
"""
function create_links(nodes)
    links = Link[]
    for node ∈ nodes[2:end]
        append!(links, create_single_link(node, nodes))
    end

    return links
end


function create_globaldata(folder, 𝒫, T, storyline::AbstractStoryline)
    data = YAML.load_file(joinpath(folder, "Global_Data.yml"))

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

    return all_dicts
end

"""
    create_nodes(folder, casedata, modeltype::EnergyModel, 𝒫)

This function read the files `Technology.yml` in the given folder subfolders to create
the nodes specified in the case description. It uses the data from the storyline subfolder
if it exists and, if not, uses the default data.
"""
function create_nodes(folder, casedata, modeltype::EnergyModel, 𝒫)
    nodes = Array{EMB.Node}([GenAvailability(1, 𝒫, 𝒫)])

    data = YAML.load_file(joinpath(folder, "Technologies.yml"))

    i = 2
    for tech ∈ techs(casedata)
        if haskey(data, tech)
            push!(
                nodes,
                create_single_node(
                    NODE_MAP[data[tech]["Type"]],
                    modeltype,
                    data[tech],
                    time_structure(casedata),
                    𝒫,
                    i,
                    storyline(casedata),
                    case(casedata),
                ),
            )
        else
            error("$(tech) not found in input data files.")
        end
        i += 1
    end

    return nodes
end

"""
    create_casedesc(folder, name, storyline::AbstractStoryline)

This function read the files of the given name in the given folder subfolders to create the case description.
"""
function create_casedesc(folder, name, storyline::AbstractStoryline)
    data = YAML.load_file(joinpath(folder, "$(name).yml"))
    return CaseDesc(copy(data["Techs"]))
end

"""
    merge_inputs(folder,storyline, case, filename)

This function merges the input files of a given filename from the given storyline folder and of the default folder.
The folder input is the root folder containing the data.
It produces merged files that can be read to run the case in a merged folder named based on the case and storyline.
"""
function merge_inputs(folder, storyline, case, filename)
    merge_dir =
        joinpath(folder, "Merged", "$(String(nameof(typeof(case))))_$(name(storyline))")

    #read both files as txt, then merge them to a single file
    open(joinpath(merge_dir, filename), "w") do file
        write(file, read(joinpath(folder, "Default", filename), String))
        write(file, "\n")
        if isfile(joinpath(folder, name(storyline), filename))
            write(file, read(joinpath(folder, name(storyline), filename), String))
        end
    end
    # Load the merged file using YAML, this removes duplicate, keeping the data coming last
    merged_data = YAML.load_file(joinpath(merge_dir, filename))
    # save this cleaned data as a yml file
    YAML.write_file(joinpath(merge_dir, filename), merged_data)
    return
end

"""
    create_casedata(folder, storyline::AbstractStoryline, case_desc_file, case, T)

This function runs the merging of the input files contained in the root data folder then creates the casedata by reading the merged files.
It produces merged files that can be read to run the case in a merged folder named based on the case and storyline.
"""
function create_casedata(folder, storyline::AbstractStoryline, case_desc_file, case, T)
    merge_folder =
        joinpath(folder, "Merged", "$(String(nameof(typeof(case))))_$(name(storyline))")
    if !isdir(merge_folder)
        mkpath(merge_folder)
    end

    merge_inputs(folder, storyline, case, "Resources.yml")
    𝒫 = create_resources(merge_folder, storyline)

    merge_inputs(folder, storyline, case, "Global_Data.yml")
    merge_inputs(folder, storyline, case, "$(case_desc_file).yml")
    casedata = CaseData(
        case,
        storyline,
        create_casedesc(merge_folder, "$(case_desc_file)", storyline),
        T,
        𝒫,
        create_globaldata(merge_folder, 𝒫, T, storyline),
        Dict("" => EmptyExtraCaseData()),
    )

    merge_inputs(folder, storyline, case, "Technologies.yml")

    return casedata, merge_folder
end

function create_casedatageo()
    print("Warning: The package EnergyModelsGeography is not loaded!")
    return
end
