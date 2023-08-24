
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
(and can contain more depending on the package used (e.g.: Areas with Geography.jl))
"""
function create_case(modeltype, folder, casedata)
# Define the different resources
    products = read_resources(folder, casedata.Storyline)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    nodes = create_nodes(folder, casedata, modeltype, products)
    links = create_links(nodes)
    global_data = casedata.GlobalData

    case = Dict(
        :nodes          => nodes,
        :links          => links,
        :products       => products,
        :T              => casedata.T,
        :global_data    => global_data,
    )

    return case
end

"""
    create_extra_data(node, nodetype, modeltype::EnergyModel, T)

The function is used to create the extra data of a node when using additional packages.
An example is ExtraInvData when using InvesmtneModels.jl. The function is redipatched
over for use with specific packages.
"""
function create_extra_data(node, nodetype, modeltype::EnergyModel, T)
    extra_data = [EmptyData()]
end
"""
    create_extra_data_stor(node, nodetype, modeltype::EnergyModel, T)

The function is used to create the extra data of a storage node when using additional
packages. An example is ExtraInvData when using InvesmtneModels.jl.
"""
function create_extra_data_stor(node, nodetype, modeltype::EnergyModel, T)
    extra_data = [EmptyData()]
end

"""
    create_single_node(nodetype, modeltype::EnergyModel, node, T::TimeStructure, products, i, storyline::StorylineType, case)

Creates a single node of the given type with the data provided in node. The function can
be redispatched for specific storylines or cases.
"""
function create_single_node(
    nodetype::Type{RefSource},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    products,
    i,
    storyline::StorylineType,
    case,
)
    tmp = RefSource(
        i,
        timeprofile(input_shape(node["Cap"]), T),
        timeprofile(input_shape(node["Opex_var"]), T),
        timeprofile(input_shape(node["Opex_fixed"]), T),
        resource_dict(Dict(node["Output"]), products),
        create_extra_data(node, nodetype, modeltype, T),
        resource_dict(Dict(node["Emissions"]), products),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefNetwork},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    products,
    i,
    storyline::StorylineType,
    case
)
    tmp = RefNetwork(
        i,
        timeprofile(input_shape(node["Cap"]), T),
        timeprofile(input_shape(node["Opex_var"]), T),
        timeprofile(input_shape(node["Opex_fixed"]), T),
        resource_dict(Dict(node["Input"]), products),
        resource_dict(Dict(node["Output"]), products),
        create_extra_data(node, nodetype, modeltype, T),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefNetworkEmissions},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    products,
    i,
    storyline::StorylineType,
    case
)
    tmp = RefNetworkEmissions(
        i,
        timeprofile(input_shape(node["Cap"]), T),
        timeprofile(input_shape(node["Opex_var"]), T),
        timeprofile(input_shape(node["Opex_fixed"]), T),
        resource_dict(Dict(node["Input"]), products),
        resource_dict(Dict(node["Output"]), products),
        resource_dict(Dict(node["Emissions"]), products),
        node["CO2_capture"],
        create_extra_data(node, nodetype, modeltype, T),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefStorage},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    products,
    i,
    storyline::StorylineType,
    case,
)
    tmp = RefStorage(
        i,
        timeprofile(input_shape(node["Rate_cap"]), T),
        timeprofile(input_shape(node["Stor_cap"]), T),
        timeprofile(input_shape(node["Opex_var"]), T),
        timeprofile(input_shape(node["Opex_fixed"]), T),
        ResourceCarrier(node[""], node["CO2Int"]),
        resource_dict(Dict(node["Input"]), products),
        resource_dict(Dict(node["Output"]), products),
        create_extra_data_stor(node, nodetype, modeltype, T),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefStorageEmissions},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    products,
    i,
    storyline::StorylineType,
    case,
)
    tmp = RefStorageEmissions(
        i,
        timeprofile(input_shape(node["Rate_cap"]), T),
        timeprofile(input_shape(node["Stor_cap"]), T),
        timeprofile(input_shape(node["Opex_var"]), T),
        timeprofile(input_shape(node["Opex_fixed"]), T),
        ResourceEmit(k, v["CO2Int"]),
        resource_dict(Dict(node["Input"]), products),
        resource_dict(Dict(node["Output"]), products),
        create_extra_data_stor(node, nodetype, modeltype, T),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefSink},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    products,
    i,
    storyline,
    case,
)
    tmp = RefSink(
        i,
        timeprofile(input_shape(node["Cap"]), T),
        Dict(Symbol(k)=>timeprofile(input_shape(v),T) for (k,v) ∈ node["Penalty"]),
        resource_dict(Dict(node["Input"]), products),
        resource_dict(Dict(node["Emissions"]), products),
    )

    return tmp
end

"""
    read_resources(folder, storyline::StorylineType)

This function read the products to be used in the case from the file Resources.yml
contained in a subfolder of the given folder. It first checks for a subfoler of the
same name as the storyline, then checks in the default subfolder.
"""
function read_resources(folder, storyline::StorylineType)
    data = YAML.load_file(joinpath(folder, "Resources.yml"))

    products = Resource[]
    for (k,v) ∈ pairs(data)
        if v["type"] == "ResourceEmit"
            push!(products, ResourceEmit(k, v["CO2Int"]))
        elseif v["type"] == "ResourceCarrier"
            push!(products, ResourceCarrier(k, v["CO2Int"]))
        end
    end

    return products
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

"""
    create_links(nodes)

This function creates appropiate link(s) between the given node and the availability node
base on the type of the given node.
"""
function create_single_link(node, nodes::Array{EMB.Node})
    tmp = [
            Direct(
                parse(Int64, string(nodes[1].id, node.id)),
                nodes[1],
                node,
                Linear(),
            ),
            Direct(
                parse(Int64, string(node.id, nodes[1].id)),
                node,
                nodes[1],
                Linear(),
            ),
    ]

    return tmp
end

function create_single_link(node::RefSource, nodes::Array{EMB.Node})
    tmp = [
            Direct(
                parse(Int64, string(node.id, nodes[1].id)),
                node,
                nodes[1],
                Linear(),
            ),
    ]

    return tmp
end

function create_single_link(node::RefSink, nodes::Array{EMB.Node})
    tmp = [
            Direct(
                parse(Int64, string(nodes[1].id, node.id)),
                nodes[1],
                node,
                Linear(),
            ),
    ]

    return tmp
end

function read_globaldata(folder, products, T, storyline::StorylineType)
    data = YAML.load_file(joinpath(folder, "Global_Data.yml"))

    all_dicts = Dict()
    for (dk, dv) ∈ data
        if typeof(dv)<:Number
            all_dicts[dk]=dv
        elseif isa(dv,Dict)
            all_dicts[dk] = Dict()
            for emit ∈ EnergyModelsBase.res_sub(products, ResourceEmit)
                for (k,v) ∈ pairs(dv)
                    if k == emit.id
                        all_dicts[dk][emit] = timeprofile(input_shape(v), T)
                    end
                end
            end
        end
    end

    return all_dicts
end

"""
    create_nodes(folder, casedata, modeltype::EnergyModel, products)

This function read the files Technology.yml in the given folder subfolders to create
the nodes specified in the case description. It uses the data from the storyline subfolder
if it exists and, if not, uses the default data.
"""
function create_nodes(folder, casedata, modeltype::EnergyModel, products)
    nodes = Array{EMB.Node}([GenAvailability(1, Dict(k  => 0 for k ∈ products), Dict(k  => 0 for k ∈ products))])

    data = YAML.load_file(joinpath(folder, "Technologies.yml"))

    i = 2
    for tech ∈ casedata.Case_desc.Techs
        if haskey(data, tech)
            push!(
                nodes,
                create_single_node(
                    Types[data[tech]["Type"]],
                    modeltype,
                    data[tech],
                    casedata.T,
                    products,
                    i,
                    casedata.Storyline,
                    casedata.Case
                )
            )
        else
            error("$(tech) not found in input data files.")
        end
        i += 1
    end

    return nodes
end

"""
    read_CaseDesc(folder, name, storyline::StorylineType)

This function read the files of the given name in the given folder subfolders to create the case description.
"""
function read_CaseDesc(folder, name, storyline::StorylineType)
    data = YAML.load_file(joinpath(folder, "$(name).yml"))
    return CaseDesc(copy(data["Techs"]))
end

"""
    merge_inputs(folder,storyline, case, filename)

This function merges the input files of a given filename from the given storyline folder and of the default folder.
The folder input is the root folder containing the data.
It produces merged files that can be read to run the case in a merged folder named based on the case and storyline.
"""
function merge_inputs(folder,storyline, case, filename)
    merge_dir = joinpath(folder,"Merged","$(String(nameof(typeof(case))))_$(storyline.Name)")

    #read both files as txt, then merge them to a single file
    open(joinpath(merge_dir, filename), "w") do file
        write(file,read(joinpath(folder, "Default", filename), String))
        write(file,"\n")
        if isfile(joinpath(folder, storyline.Name, filename))
            write(file,read(joinpath(folder, storyline.Name, filename), String))
        end
    end
    # Load the merged file using YAML, this removes duplicate, keeping the data coming last
    merged_data = YAML.load_file(joinpath(merge_dir, filename))
    # save this cleaned data as a yml file
    YAML.write_file(joinpath(merge_dir, filename),merged_data)
    return
end

"""
    create_casedata(folder, storyline::StorylineType, case_desc_file, case, T)

This function runs the merging of the input files contained in the root data folder then creates the casedata by reading the merged files.
It produces merged files that can be read to run the case in a merged folder named based on the case and storyline.
"""
function create_casedata(folder, storyline::StorylineType, case_desc_file, case, T)

    merge_folder=joinpath(folder,"Merged","$(String(nameof(typeof(case))))_$(storyline.Name)")
    if !isdir(merge_folder)
        mkpath(merge_folder)
    end

    merge_inputs(folder, storyline, case, "Resources.yml")
    products = read_resources(merge_folder, storyline)

    merge_inputs(folder, storyline, case, "Global_Data.yml")
    merge_inputs(folder, storyline, case, "$(case_desc_file).yml")
    casedata = CaseData(
        case,
        storyline,
        read_CaseDesc(merge_folder, "$(case_desc_file)", storyline),
        T,
        products,
        read_globaldata(merge_folder, products, T, storyline),
        Dict("" => EmptyExtraCaseData()),
    )

    merge_inputs(folder, storyline, case, "Technologies.yml")

    return casedata, merge_folder
end
