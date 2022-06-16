function read_TransmissionModes(folder)
    if isfile("$(folder)\\$(storyline.Name)\\TransmissionModes.json")
        data = JSON3.read(read("$(folder)\\$(Storyline.Name)\\TransmissionModes.json",String))
        data_def=true
    else
        data_def=false
    end
    default_data = JSON3.read(read("$(folder)\\Default\\TransmissionModes.json",String))

    transmissionmodes = []
    i=1
    for tm ∈ unique([t.Modes for t ∈ casedata.CaseDesc.Transmissions])
        if data_def && haskey(data, tm) # also possible to remove data_def and use @isdefined(data), must check performance
            push!(transmissionmodes,create_single_tm(casedata.TMTypes[data[tm]["Type"]],modeltype,tm,data[tm],casedata.T,products,casedata.Storyline,casedata.Case))
        elseif haskey(default_data, tm)
            push!(transmissionmodes,create_single_tm(casedata.TMTypes[default_data[tm]["Type"]],modeltype,tm,default_data[tm],casedata.T,products,casedata.Storyline,casedata.Case))
        else 
            error("$(tm) not found in input data files.")
        end
        i+=1
    end
    return transmissionmodes

end


function create_single_tm(tmtype::Type{Geography.RefStatic},modeltype,tmname,tm,T::TimeStructures.TimeStructure,products,storyline,case)
return Geography.RefStatic(tmname,product_tm(tm,products),parse(Float64,tm["Trans_Cap"]),parse(Float64,tm["Trans_Loss"]),parse(Int,tm["Direction"]))
end

function create_single_tm(tmtype::Type{Geography.RefDynamic},modeltype,tmname,tm,T::TimeStructures.TimeStructure,products,storyline,case)
    return Geography.RefStatic(tmname,product_tm(tm,products),parse(Float64,tm["Trans_Cap"]),parse(Float64,tm["Trans_Loss"]),parse(Int,tm["Direction"]))
end

function create_areas_nodes_links(folder,casedata,modeltype,products)
    if isfile("$(folder)\\$(casedata.Storyline.Name)\\Technologies.json")
        data= JSON3.read(read("$(folder)\\$(casedata.Storyline.Name)\\Technologies.json",String))
        data_def=true
    else
        data_def=false
        data=[]
    end
    default_data= JSON3.read(read("$(folder)\\Default\\Technologies.json",String))

    nodes=[]
    links=[]
    areas=[]
    for i ∈ 1:length(casedata.CaseDesc.Areas)
        area=keys(casedata.CaseDesc.Areas)[i]
        sub_nodes=create_nodes(i, casedata, data_def, data, default_data, modeltype, products)
        sub_links=create_links(sub_nodes)
        push!(areas,Geography.Area(i, area, casedata.CaseDesc.Areas[area]["Lat"], casedata.CaseDesc.Areas[area]["Long"], sub_nodes[1]))
        append!(nodes, sub_nodes)
        append!(links, sub_links)
    end       
    return areas, nodes, links
end



function create_nodes(i, casedata, data_def, data, default_data, modeltype, products)
    nodes=Array{EnergyModelsBase.Node}([EnergyModelsBase.GenAvailability(parse(Int,"$i"*"1"), Dict(k  => 0 for k ∈ products), Dict(k  => 0 for k ∈ products))])

    j=2
    for tech ∈ casedata.CaseDesc.Techs[kays(casedata.CaseDesc.Areas)[i]]
        if data_def && haskey(data, tech) 
            push!(nodes,create_single_node(casedata.Types[data[tech]["Type"]],modeltype,data[tech],casedata.T,products,parse(Int,"$i"*"$j"),casedata.Storyline,casedata.Case))
        elseif haskey(default_data, tech)
            push!(nodes,create_single_node(casedata.Types[default_data[tech]["Type"]],modeltype,default_data[tech],casedata.T,products,parse(Int,"$i"*"$j"),casedata.Storyline,casedata.Case))
        else 
            error("$(tech) not found in input data files.")
        end
        j+=1
    end
    return nodes
end

function create_transmission(casedata, areas, transmissionmodes)
    transmissions=[]
    for t ∈ casedata.CaseDesc.Transmissions
        push!(transmissions, Geography.Transmission(to_area(t.From,areas),to_area(t.To,areas),[to_modes(x,transmissionmodes) for x ∈ t.Modes], create_extra_data_trans(t,modeltype,T)))
    end
    return transmissions
end

function create_extra_data_trans(transmission,modeltype,T::TimeStructures.TimeStructure)
    extra_data = [Dict(""=> EnergyModelsBase.EmptyData())]
end


function create_case(modeltype,folder,casedata)

    # Define the different resources
    products = read_resources(folder,casedata.Storyline)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k  => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k  => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    transmission_modes= read_TransmissionModes(folder)

    areas, nodes, links= create_areas_nodes_links(folder,casedata,modeltype,products)
    transmission=create_transmissions()
    global_data = create_globaldata(folder,products,casedata.T,casedata.Storyline)

    case = Dict(
        :areas          => areas
        :transmission   => transmission
        :nodes          => nodes,
        :links          => links,
        :products       => products,
        :T              => casedata.T,
        :global_data    => global_data,
        )
    return case
end

function read_CaseDesc(folder,name) 
    if isfile("$(folder)\\$(storyline.Name)\\$(name).json")
        data = JSON3.read(read("$(folder)\\$(Storyline.Name)\\$(name).json",String))
    else
        data = JSON3.read(read("$(folder)\\Default\\$(name).json",String))
    end
return GeoCaseDesc(copy(data["Areas"]),copy(data["Techs"]),copy(data["Transmissions"]))
end