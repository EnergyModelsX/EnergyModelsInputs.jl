#= 
function create_scenarios(folder)
    
    data= JSON.parsefile("$(folder)\\Scenarios.json")
    scenarios = []
    for (k,v) ∈ pairs(data)
        push!(scenarios,Scenarios(k,collect(keys(v)),v))
    end
    return scenarios
end =#

function run_model(model,optimizer,folder,casedata)
"""

"""
    case=create_case(model,folder,casedata)
    
    m = EnergyModelsBase.create_model(case, model)

    set_optimizer(m, optimizer)
    optimize!(m)
    return m,case
end

function create_case(modeltype,folder,casedata)

    # Define the different resources
    products = read_resources(folder,casedata.Storyline)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k  => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k  => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    nodes=create_nodes(folder,casedata,modeltype,products)
    links = create_links(nodes)
    global_data = create_globaldata(folder,products,casedata.T,casedata.Storyline)

    case = Dict(
        :nodes          => nodes,
        :links          => links,
        :products       => products,
        :T              => casedata.T,
        :global_data    => global_data,
        )
    return case
end


function create_extra_data(node,nodetype,modeltype,T)
    if isempty(node["Data"])
        extra_data = Dict(""=> EnergyModelsBase.EmptyData())
    else
        extra_data = node["Data"]
    end
end

function create_extra_data_stor(node,nodetype,modeltype,T)
    if isempty(node["Data"])
        extra_data = Dict(""=> EnergyModelsBase.EmptyData())
    else
        extra_data = node["Data"]
    end
end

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

#TO DO convert int from data read to FixedProfile.

#= function create_node_data(::NodeType,::ScenarioType)


end  =#

function read_resources(folder,Storyline::StorylineType)
"""
Loads the file Resources.json located in the given folder.
"""
    #data = JSON.parsefile("$(folder)\\Resources.json")
    if isfile("$(folder)\\$(storyline.Name)\\Resources.json")
        data = JSON3.read(read("$(folder)\\$(Storyline.Name)\\Resources.json",String))
    else
        data = JSON3.read(read("$(folder)\\Default\\Resources.json",String))
    end
    products = []
    for (k,v) ∈ pairs(data)
        if v["type"]=="ResourceEmit"
            push!(products,EnergyModelsBase.ResourceEmit(k,v["CO2Int"]))
        elseif v["type"]=="ResourceCarrier"
            push!(products,EnergyModelsBase.ResourceCarrier(k,v["CO2Int"]))
        end
    end
    return products
end

function create_links(nodes)
    links=[]
    for node ∈ nodes[2:end]
        append!(links,create_single_link(node,nodes))
    end
    return links
end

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


function create_globaldata(folder,products,T,Storyline::StorylineType)
    #data = JSON.parsefile("$(folder)\\Global_Data.json")
    if isfile("$(folder)\\$(storyline.Name)\\Resources.json")
        data = JSON3.read(read("$(folder)\\$(Storyline.Name)\\Global_Data.json",String))
    else
        data = JSON3.read(read("$(folder)\\Default\\Global_Data.json",String))
    end
    gbd=Dict()
    for emit ∈ EnergyModelsBase.res_sub(products, EnergyModelsBase.ResourceEmit)
        for (k,v) ∈ pairs(data)
            if k == emit.id
                gbd[emit] = timeprofile(input_shape(v),T)
            end
        end
    end
    return EnergyModelsBase.GlobalData(gbd)
end


#allsame(x) = all(y -> y == first(x), x)

function create_nodes(folder,casedata,modeltype,products)
    nodes=Array{EnergyModelsBase.Node}([EnergyModelsBase.GenAvailability(1, Dict(k  => 0 for k ∈ products), Dict(k  => 0 for k ∈ products))])
    #data= JSON.parsefile("$(folder)\\Technologies.json")
    if isfile("$(folder)\\$(casedata.Storyline.Name)\\Technologies.json")
        data= JSON3.read(read("$(folder)\\$(casedata.Storyline.Name)\\Technologies.json",String))
        data_def=true
    else
        data_def=false
    end
    default_data= JSON3.read(read("$(folder)\\Default\\Technologies.json",String))
    i=2
    for tech ∈ casedata.CaseDesc.Techs
        if data_def && haskey(data, tech) # also possible to remove data_def and use @isdefined(data), must check performance
            push!(nodes,create_single_node(casedata.Types[data[tech]["Type"]],modeltype,data[tech],casedata.T,products,i,casedata.Storyline,casedata.Case))
        elseif haskey(default_data, tech)
            push!(nodes,create_single_node(casedata.Types[default_data[tech]["Type"]],modeltype,default_data[tech],casedata.T,products,i,casedata.Storyline,casedata.Case))
        else 
            error("$(tech) not found in input data files.")
        end
        i+=1
    end
    return nodes
end

function read_CaseDesc(folder) # should we provide a file name as well. This would allow to keep several case descriptions, for example for use with or without investments or for runnign different cases.
    if isfile("$(folder)\\$(storyline.Name)\\CaseDesc.json")
        data = JSON3.read(read("$(folder)\\$(Storyline.Name)\\CaseDesc.json",String))
    else
        data = JSON3.read(read("$(folder)\\Default\\CaseDesc.json",String))
    end
return CaseDesc(copy(data))
end

function read_CaseDesc(folder,name) 
    if isfile("$(folder)\\$(storyline.Name)\\$(name).json")
        data = JSON3.read(read("$(folder)\\$(Storyline.Name)\\$(name).json",String))
    else
        data = JSON3.read(read("$(folder)\\Default\\$(name).json",String))
    end
return CaseDesc(copy(data))
end