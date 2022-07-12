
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
function create_case(modeltype::EnergyModel, folder, casedata)
# Define the different resources
    products = read_resources(folder, casedata.Storyline)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    nodes = create_nodes(folder, casedata, modeltype, products)
    links = create_links(nodes)
    global_data = create_globaldata(folder, products, casedata.T, casedata.Storyline, modeltype)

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
    extra_data = Dict("" => EmptyData())
end
"""
    create_extra_data_stor(node, nodetype, modeltype::EnergyModel, T)

The function is used to create the extra data of a storage node when using additional 
packages. An example is ExtraInvData when using InvesmtneModels.jl. 
"""
function create_extra_data_stor(node, nodetype, modeltype::EnergyModel, T)
    extra_data = Dict("" => EmptyData())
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
        resource_dict(Dict(node["Emissions"]), products),
        create_extra_data(node, nodetype, modeltype, T),
    )

    return tmp
end

function create_single_node(
    nodetype::Type{RefGeneration},
    modeltype::EnergyModel,
    node,
    T::TimeStructure,
    products,
    i,
    storyline::StorylineType,
    case
)
    tmp = RefGeneration(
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
        Dict(k=>timeprofile(v,T) for (k,v) ∈ node["Penalty"]),
        resource_dict(Dict(node["Input"]), products),
        resource_dict(Dict(node["Emissions"]), products),
    )

    return tmp
end

"""
    read_resources(folder, storyline::StorylineType)

This function read the products to be used in the case from the file Resources.json
contained in a subfolder of the given folder. It first checks for a subfoler of the 
same name as the storyline, then checks in the default subfolder.
"""
function read_resources(folder, storyline::StorylineType)
    #data = JSON.parsefile("$(folder)\\Resources.json")
    if isfile(joinpath(folder, storyline.Name, "Resources.json"))
        data = JSON3.read(read(joinpath(folder, storyline.Name, "Resources.json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default", "Resources.json")))
    end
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

"""
    create_globaldata(folder, products, T, storyline::StorylineType, modeltype::EnergyModel)

This function reads the gloabal data from Global_Data.json in the given folder and storyline of Default subfolder. 
"""
function create_globaldata(folder, products, T, storyline::StorylineType, modeltype::EnergyModel)
    #data = JSON.parsefile("$(folder)\\Global_Data.json")
    if isfile(joinpath(folder, storyline.Name, "Global_Data.json"))
        data = JSON3.read(read(joinpath(folder, storyline.Name, "Global_Data.json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default", "Global_Data.json")))
    end
    gbd = Dict()
    for emit ∈ EMB.res_sub(products, ResourceEmit)
        for (k,v) ∈ pairs(data["Emission_Limit"])
            if k == emit.id
                gbd[emit] = timeprofile(input_shape(v), T)
            end
        end
    end

    return GlobalData(gbd)
end

"""
    create_nodes(folder, casedata, modeltype::EnergyModel, products)

This function read the files Technology.json in the given folder subfolders to create
the nodes specified in the case description. It uses the data from the storyline subfolder
if it exists and, if not, uses the default data.
"""
function create_nodes(folder, casedata, modeltype::EnergyModel, products)
    nodes = Array{EMB.Node}([GenAvailability(1, Dict(k  => 0 for k ∈ products), Dict(k  => 0 for k ∈ products))])
    #data= JSON.parsefile("$(folder)\\Technologies.json")
    if isfile(joinpath(folder, casedata.Storyline.Name, "Technologies.json"))
        data = JSON3.read(read(joinpath(folder, casedata.Storyline.Name, "Technologies.json")))
        data_def = true
    else
        data_def = false
    end
    default_data = JSON3.read(read(joinpath(folder, "Default", "Technologies.json")))
    i = 2
    for tech ∈ casedata.Case_desc.Techs
        if data_def && haskey(data, tech) # also possible to remove data_def and use @isdefined(data), must check performance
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
        elseif haskey(default_data, tech)
            push!(
                nodes,
                create_single_node(
                    Types[default_data[tech]["Type"]],
                    modeltype,
                    default_data[tech],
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
    read_CaseDesc(folder, storyline::StorylineType)

This function read the files CaseDesc.json in the given folder subfolders to create the case description.
"""
function read_CaseDesc(folder, storyline::StorylineType)
    if isfile(joinpath(folder, storyline.Name, "CaseDesc.json"))
        data = JSON3.read(read(joinpath(folder, storyline.Name, "CaseDesc.json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default", "CaseDesc.json")))
    end

    return CaseDesc(copy(data))
end

"""
    read_CaseDesc(folder, name, storyline::StorylineType)

This function read the files of the given name in the given folder subfolders to create the case description.
"""
function read_CaseDesc(folder, name, storyline::StorylineType) 
    if isfile(joinpath(folder, storyline.Name, "$(name).json"))
        data = JSON3.read(read(joinpath(folder, storyline.Name, "$(name).json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default", "$(name).json")))
    end

    return CaseDesc(copy(data))
end