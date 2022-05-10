#= 
function create_scenarios(folder)
    
    data= JSON.parsefile("$(folder)\\Scenarios.json")
    scenarios = []
    for (k,v) ∈ pairs(data)
        push!(scenarios,Scenarios(k,collect(keys(v)),v))
    end
    return scenarios
end =#

function run_model(modeltype::EnergyModelsBase.OperationalModel,optimizer,folder,scenario::ScenarioType)
"""

"""
    case=create_case(modeltype,folder,scenario)
    model = EnergyModelsBase.OperationalModel()
    m = EnergyModelsBase.create_model(case, model)

    set_optimizer(m, optimizer)
    optimize!(m)

end

#= function create_case(modeltype::EnergyModelsBase.OperationalModel,folder,scenario::ScenarioType,types)

    # Define the different resources
    products = read_resources(folder)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k  => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k  => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    nodes=[GenAvailability(1, 𝒫₀, 𝒫₀)]
    data= JSON.parsefile("$(folder)\\Technologies.json")
    i=2
    for tech ∈ scenario.Techs
        push!(nodes,create_single_node(types[data[tech]["Type"]],scenario,modeltype,data[tech],i))
        i+=1
    end
    links = create_links()
    global_data = create_globaldata()

    case = Dict(
        :nodes          => nodes,
        :links          => links,
        :products       => products,
        :T              => T,
        :global_data    => global_data,
        )
    return case
end =#

function create_case(modeltype::EnergyModelsBase.OperationalModel,folder,casedata)

    # Define the different resources
    products = read_resources(folder)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k  => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k  => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    nodes=Array{EnergyModelsBase.Node}([EnergyModelsBase.GenAvailability(1, 𝒫₀, 𝒫₀)])
    data= JSON.parsefile("$(folder)\\Technologies.json")
    i=2
    for tech ∈ casedata.Scenario.Techs
        push!(nodes,create_single_node(casedata.Types[data[tech]["Type"]],modeltype,data[tech],casedata.T,products,i))
        i+=1
    end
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

function timeprofile(x::Number,T::TimeStructures.TimeStructure)
return TimeStructures.FixedProfile(x)
end

function timeprofile(x::Array{Number},T::TimeStructures.TimeStructure)
    if length(x) == T.len
        return TimeStructures.StrategicFixedProfile(x)
    else
        return TimeStructures.OperationalFixedProfile(x)
    end
end

function timeprofile(x::Array{Number,2},T::TimeStructures.TimeStructure)
    return TimeStructures.DynamicProfile(x)
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefSource},modeltype::EnergyModelsBase.OperationalModel,node,T::TimeStructures.TimeStructure,products,i)
    if isempty(node["Data"])
        extra_data = Dict(""=> EnergyModelsBase.EmptyData())
    else
        extra_data = node["Data"]
    end
    cap= input_shape(node["Cap"])
    opex_var=
    opex_fixed=
    return EnergyModelsBase.RefSource(i,timeprofile(node["Cap"],T),timeprofile(node["Opex_var"],T),timeprofile(node["Opex_fixed"],T), resource_dict(node["Output"],products), resource_dict(node["Emissions"],products),extra_data)
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefGeneration},modeltype::EnergyModelsBase.OperationalModel,node,T::TimeStructures.TimeStructure,products,i)
    if isempty(node["Data"])
        extra_data = Dict(""=> EnergyModelsBase.EmptyData())
    else
        extra_data = node["Data"]
    end
    return EnergyModelsBase.RefGeneration(i,timeprofile(node["Cap"],T),timeprofile(node["Opex_var"],T),timeprofile(node["Opex_fixed"],T), resource_dict(node["Input"],products), resource_dict(node["Output"],products), resource_dict(node["Emissions"],products), node["CO2_capture"],extra_data)
end

function create_single_node(nodetype::Type{EnergyModelsBase.RefSink},modeltype::EnergyModelsBase.OperationalModel,node,T::TimeStructures.TimeStructure,products,i)
    return EnergyModelsBase.RefSink(i,timeprofile(node["Cap"],T),resource_dict(node["Penalty"],products), resource_dict(node["Input"],products), resource_dict(node["Emissions"],products))
end

#TO DO convert int from data read to FixedProfile.

#= function create_node_data(::NodeType,::ScenarioType)


end  =#

function read_resources(folder)
"""
Loads the file Resources.json located in the given folder.
"""
    data= JSON.parsefile("$(folder)\\Resources.json")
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
        push!(links, EnergyModelsBase.Direct(parse(Int64,string(nodes[1].id, node.id)), nodes[1].id, node.id, EnergyModelsBase.Linear()))
        push!(links, EnergyModelsBase.Direct(parse(Int64,string(node.id, nodes[1].id)), node.id, nodes[1].id, EnergyModelsBase.Linear()))
    end
    return links
end


function create_globaldata(folder,products,T)
    data = JSON.parsefile("$(folder)\\Global_Data.json")
    gbd=Dict()
    for emit ∈ EnergyModelsBase.res_sub(products, EnergyModelsBase.ResourceEmit)
        for (k,v) ∈ pairs(data)
            if k == emit.id
                gbd[emit] = timeprofile(v,T)
            end
        end
    end
    return gbd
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

function input_shape(inp::Number)
    return inp
end

function inputshape(inp::Vector)
    lens=[length(x) for x ∈ inp]
    if allsame(lens)
        reshape(inp,(length(inp),lens[1]))
end
allsame(x) = all(y -> y == first(x), x)