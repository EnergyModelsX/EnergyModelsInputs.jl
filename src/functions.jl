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
    products = read_resources(folder)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k  => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k  => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    nodes=create_nodes(folder,casedata,modeltype,products)
    links = create_links(nodes)
    global_data = create_globaldata(folder,products,casedata.T)

    case = Dict(
        :nodes          => nodes,
        :links          => links,
        :products       => products,
        :T              => casedata.T,
        :global_data    => global_data,
        )
    return case
end

function timeprofile(x::Real,T::TimeStructures.TimeStructure)
return TimeStructures.FixedProfile(x)
end

function timeprofile(x::Array{<:Real,1},T::TimeStructures.TimeStructure)
    if length(x) == T.len
        return TimeStructures.StrategicFixedProfile(x)
    else
        return TimeStructures.OperationalFixedProfile(x)
    end
end

function timeprofile(x::Nothing,T::TimeStructures.TimeStructure)
    return TimeStructures.FixedProfile(0)
end

#= function timeprofile(x::Vector{<:Real},T::TimeStructures.TimeStructure)
    if length(x) == T.len
        return TimeStructures.StrategicFixedProfile(x)
    else
        return TimeStructures.OperationalFixedProfile(x)
    end
end =#

function timeprofile(x::Array{<:Real,2},T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end

function timeprofile(x::AbstractArray{<:Real,2},T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end

function timeprofile(x::AbstractMatrix,T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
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

function create_single_node(nodetype::Type{EnergyModelsBase.RefSource},modeltype,node,T::TimeStructures.TimeStructure,products,i,scenario)
    return EnergyModelsBase.RefSource(i,timeprofile(input_shape(node["Cap"]),T),
    timeprofile(input_shape(node["Opex_var"]),T),
    timeprofile(input_shape(node["Opex_fixed"]),T),
    resource_dict(Dict(node["Output"]),products),
    resource_dict(Dict(node["Emissions"]),products),
    create_extra_data(node,nodetype,modeltype,T))
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefGeneration},modeltype,node,T::TimeStructures.TimeStructure,products,i,scenario)
    return EnergyModelsBase.RefGeneration(i,timeprofile(input_shape(node["Cap"]),T),
    timeprofile(input_shape(node["Opex_var"]),T),
    timeprofile(input_shape(node["Opex_fixed"]),T),
    resource_dict(Dict(node["Input"]),products),
    resource_dict(Dict(node["Output"]),products),
    resource_dict(Dict(node["Emissions"]),products), node["CO2_capture"],
    create_extra_data(node,nodetype,modeltype,T))
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefStorage},modeltype,node,T::TimeStructures.TimeStructure,products,i,scenario)
    return EnergyModelsBase.RefStorage(i,timeprofile(input_shape(node["Rate_cap"]),T),timeprofile(input_shape(node["Stor_cap"]),T),
    timeprofile(input_shape(node["Opex_var"]),T),
    timeprofile(input_shape(node["Opex_fixed"]),T),
    resource_dict(Dict(node["Input"]),products),
    resource_dict(Dict(node["Output"]),products),
    create_extra_data_stor(node,nodetype,modeltype,T))
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefSink},modeltype,node,T::TimeStructures.TimeStructure,products,i,scenario)
    return EnergyModelsBase.RefSink(i,timeprofile(input_shape(node["Cap"]),T),
    Dict(node["Penalty"]),
    resource_dict(Dict(node["Input"]),products),
    resource_dict(Dict(node["Emissions"]),
      products))
end

#TO DO convert int from data read to FixedProfile.

#= function create_node_data(::NodeType,::ScenarioType)


end  =#

function read_resources(folder)
"""
Loads the file Resources.json located in the given folder.
"""
    #data = JSON.parsefile("$(folder)\\Resources.json")
    data = JSON3.read(read("$(folder)\\Resources.json",String))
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


function create_globaldata(folder,products,T)
    #data = JSON.parsefile("$(folder)\\Global_Data.json")
    data = JSON3.read(read("$(folder)\\Global_Data.json",String))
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

function resource_dict(dic::Dict{String, Any},products)
""" Converts the string inside a dict to elements of type Resource from the package EnergyModelsBase """
    new_dic=Dict()
    for resource ∈ products for (k,v) ∈ pairs(dic)
        if k == resource.id
            new_dic[resource] = v
        end
    end end 
    return new_dic
end

function resource_dict(dic::Dict{Symbol, Any},products)
    """ Converts the string inside a dict to elements of type Resource from the package EnergyModelsBase """
    new_dic=Dict()
    for resource ∈ products for (k,v) ∈ pairs(dic)
        if k == resource.id
            new_dic[resource] = v
        end
    end end 
    return new_dic
end

function input_shape(inp::Real)
    return inp
end

function input_shape(inp::Array{<:Real,1})
    return inp
end

function input_shape(inp::JSON3.Array)
    return copy(reduce(hcat,[Array(x) for x ∈ inp])') # the copy changes the type from a transpose to a matrice
end

function input_shape(inp::JSON3.Array{Int64})
    return [x for x ∈ inp] # the copy changes the type from a transpose to a matrice
end

function input_shape(inp::JSON3.Array{Float64})
    return [x for x ∈ inp] # the copy changes the type from a transpose to a matrice
end
#allsame(x) = all(y -> y == first(x), x)

function create_nodes(folder,casedata,modeltype,products)
    nodes=Array{EnergyModelsBase.Node}([EnergyModelsBase.GenAvailability(1, Dict(k  => 0 for k ∈ products), Dict(k  => 0 for k ∈ products))])
    #data= JSON.parsefile("$(folder)\\Technologies.json")
    data= JSON3.read(read("$(folder)\\Technologies.json",String))
    i=2
    for tech ∈ casedata.Scenario.Techs
        push!(nodes,create_single_node(casedata.Types[data[tech]["Type"]],modeltype,data[tech],casedata.T,products,i,casedata.Scenario))
        i+=1
    end
    return nodes
end