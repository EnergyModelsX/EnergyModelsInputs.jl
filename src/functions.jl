
"""
    run_model(model,optimizer,folder,casedata)

The function is used to run an instance of the model (case creation including data reading, model creation and optimization) using the given modeltype, optimizer, casedata and name of the folder containing the input data.
"""
function run_model(model,optimizer,folder,casedata)
    case=create_case(model,folder,casedata)
    
    m = EnergyModelsBase.create_model(case, model)

    set_optimizer(m, optimizer)
    optimize!(m)
    return m,case
end

"""
    create_case(modeltype,folder,casedata)

The function is used to create an instance of the case to be run using the given modeltype, casedata and name of the folder containing the input data.
The case returned contains the nodes, links products, timestructure and global data (and can contain more depending on the package used (e.g.: Areas with Geography.jl))
"""
function create_case(modeltype,folder,casedata)

    # Define the different resources
    products = read_resources(folder,casedata.Storyline)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k  => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k  => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    nodes=create_nodes(folder,casedata,modeltype,products)
    links = create_links(nodes)
    global_data = create_globaldata(folder,products,casedata.T,casedata.Storyline,modeltype)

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
    create_extra_data(node,nodetype,modeltype,T)

The function is used to create the extra data of a node when using additional packages. An example is ExtraInvData when using InvesmtneModels.jl.
The function is redipatched over for use with specific packages. 
"""
function create_extra_data(node,nodetype,modeltype,T)
    extra_data = Dict(""=> EnergyModelsBase.EmptyData())
end
"""
    create_extra_data_stor(node,nodetype,modeltype,T)

The function is used to create the extra data of a storage node when using additional packages. An example is ExtraInvData when using InvesmtneModels.jl. 
"""
function create_extra_data_stor(node,nodetype,modeltype,T)
    extra_data = Dict(""=> EnergyModelsBase.EmptyData())
end

"""
    create_single_node(nodetype,modeltype,node,T::TimeStructures.TimeStructure,products,i,storyline,case)

Creates a single node of the given type with the data provided in node. The function can be redispatched for specific storylines or cases.
"""
function create_single_node(nodetype::Type{EnergyModelsBase.RefSource},modeltype,node,T::TimeStructures.TimeStructure,products,i,storyline,case)
    return EnergyModelsBase.RefSource(i,timeprofile(input_shape(node["Cap"]),T),
    timeprofile(input_shape(node["Opex_var"]),T),
    timeprofile(input_shape(node["Opex_fixed"]),T),
    resource_dict(Dict(node["Output"]),products),
    resource_dict(Dict(node["Emissions"]),products),
    create_extra_data(node,nodetype,modeltype,T))
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefGeneration},modeltype,node,T::TimeStructures.TimeStructure,products,i,storyline,case)
    return EnergyModelsBase.RefGeneration(i,timeprofile(input_shape(node["Cap"]),T),
    timeprofile(input_shape(node["Opex_var"]),T),
    timeprofile(input_shape(node["Opex_fixed"]),T),
    resource_dict(Dict(node["Input"]),products),
    resource_dict(Dict(node["Output"]),products),
    resource_dict(Dict(node["Emissions"]),products), node["CO2_capture"],
    create_extra_data(node,nodetype,modeltype,T))
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefStorage},modeltype,node,T::TimeStructures.TimeStructure,products,i,storyline,case)
    return EnergyModelsBase.RefStorage(i,timeprofile(input_shape(node["Rate_cap"]),T),timeprofile(input_shape(node["Stor_cap"]),T),
    timeprofile(input_shape(node["Opex_var"]),T),
    timeprofile(input_shape(node["Opex_fixed"]),T),
    resource_dict(Dict(node["Input"]),products),
    resource_dict(Dict(node["Output"]),products),
    create_extra_data_stor(node,nodetype,modeltype,T))
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefSink},modeltype,node,T::TimeStructures.TimeStructure,products,i,storyline,case)
    return EnergyModelsBase.RefSink(i,timeprofile(input_shape(node["Cap"]),T),
    Dict(k=>timeprofile(v,T) for (k,v) ∈ node["Penalty"]),
    resource_dict(Dict(node["Input"]),products),
    resource_dict(Dict(node["Emissions"]),products))
end

"""
    read_resources(folder,Storyline::StorylineType)

This function read the products to be used in the case from the file Resources.json contained in a subfolder of the given folder. 
It first checks for a subfoler of the same name as the storyline, then checks in the Default subfolder.
"""
function read_resources(folder,Storyline::StorylineType)
    #data = JSON.parsefile("$(folder)\\Resources.json")
    if isfile(joinpath(folder, Storyline.Name, "Resources.json"))
        data = JSON3.read(read(joinpath(folder, Storyline.Name, "Resources.json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default", "Resources.json")))
    end
    products = EnergyModelsBase.Resource[]
    for (k,v) ∈ pairs(data)
        if v["type"]=="ResourceEmit"
            push!(products,EnergyModelsBase.ResourceEmit(k,v["CO2Int"]))
        elseif v["type"]=="ResourceCarrier"
            push!(products,EnergyModelsBase.ResourceCarrier(k,v["CO2Int"]))
        end
    end
    return products
end

"""
    create_links(nodes)

This function creates links between all the given nodes and the availability node.
"""
function create_links(nodes)
    links=EnergyModelsBase.Link[]
    for node ∈ nodes[2:end]
        append!(links,create_single_link(node,nodes))
    end
    return links
end

"""
    create_links(nodes)

This function creates appropiate link(s) between the given node and the availability node base on the type of the given node.
"""
function create_single_link(node,nodes::Array{EnergyModelsBase.Node})
    temp=[
    EnergyModelsBase.Direct(parse(Int64,string(nodes[1].id, node.id)),
    nodes[1], node, EnergyModelsBase.Linear()),
    EnergyModelsBase.Direct(parse(Int64,string(node.id, nodes[1].id)),
    node, nodes[1], EnergyModelsBase.Linear())]
    return temp
end

function create_single_link(node::EnergyModelsBase.RefSource,nodes::Array{EnergyModelsBase.Node})
    temp=[
    EnergyModelsBase.Direct(parse(Int64,string(node.id, nodes[1].id)),
    node, nodes[1], EnergyModelsBase.Linear())]
    return temp
end

function create_single_link(node::EnergyModelsBase.RefSink,nodes::Array{EnergyModelsBase.Node})
    temp=[
    EnergyModelsBase.Direct(parse(Int64,string(nodes[1].id, node.id)),
    nodes[1], node, EnergyModelsBase.Linear())]
    return temp
end

"""
    create_globaldata(folder,products,T,Storyline::StorylineType,modeltype)

This function reads the gloabal data from Global_Data.json in the given folder and Storyline of Default subfolder. 
"""
function create_globaldata(folder,products,T,Storyline::StorylineType,modeltype)
    #data = JSON.parsefile("$(folder)\\Global_Data.json")
    if isfile(joinpath(folder, Storyline.Name,"Global_Data.json"))
        data = JSON3.read(read(joinpath(folder, Storyline.Name,"Global_Data.json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default","Global_Data.json")))
    end
    gbd=Dict()
    for emit ∈ EnergyModelsBase.res_sub(products, EnergyModelsBase.ResourceEmit)
        for (k,v) ∈ pairs(data["Emission_Limit"])
            if k == emit.id
                gbd[emit] = timeprofile(input_shape(v),T)
            end
        end
    end
    return EnergyModelsBase.GlobalData(gbd)
end

"""
    create_nodes(folder,casedata,modeltype,products)

This function read the files Technology.json in the given folder subfolders to create the nodes specified in the case description.
It uses the data from the Storyline subfolder if it exists and, if not, uses the default data.
"""
function create_nodes(folder,casedata,modeltype,products)
    nodes=Array{EnergyModelsBase.Node}([EnergyModelsBase.GenAvailability(1, Dict(k  => 0 for k ∈ products), Dict(k  => 0 for k ∈ products))])
    #data= JSON.parsefile("$(folder)\\Technologies.json")
    if isfile(joinpath(folder, casedata.Storyline.Name,"Technologies.json"))
        data= JSON3.read(read(joinpath(folder, casedata.Storyline.Name,"Technologies.json")))
        data_def=true
    else
        data_def=false
    end
    default_data= JSON3.read(read(joinpath(folder, "Default","Technologies.json")))
    i=2
    for tech ∈ casedata.CaseDesc.Techs
        if data_def && haskey(data, tech) # also possible to remove data_def and use @isdefined(data), must check performance
            push!(nodes,create_single_node(Types[data[tech]["Type"]],modeltype,data[tech],casedata.T,products,i,casedata.Storyline,casedata.Case))
        elseif haskey(default_data, tech)
            push!(nodes,create_single_node(Types[default_data[tech]["Type"]],modeltype,default_data[tech],casedata.T,products,i,casedata.Storyline,casedata.Case))
        else 
            error("$(tech) not found in input data files.")
        end
        i+=1
    end
    return nodes
end

"""
    read_CaseDesc(folder)

This function read the files CaseDesc.json in the given folder subfolders to create the case description.
"""
function read_CaseDesc(folder, Storyline::StorylineType)
    if isfile(joinpath(folder, Storyline.Name,"CaseDesc.json"))
        data = JSON3.read(read(joinpath(folder, Storyline.Name,"CaseDesc.json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default","CaseDesc.json")))
    end
return CaseDesc(copy(data))
end
"""
    read_CaseDesc(folder,name)

This function read the files of the given name in the given folder subfolders to create the case description.
"""
function read_CaseDesc(folder,name, Storyline::StorylineType) 
    if isfile(joinpath(folder, Storyline.Name, "$(name).json"))
        data = JSON3.read(read(joinpath(folder, Storyline.Name, "$(name).json")))
    else
        data = JSON3.read(read(joinpath(folder, "Default", "$(name).json")))
    end
return CaseDesc(copy(data))
end