
"""
run_model(model, optimizer, folder, casedata)

The function is used to run an instance of the model (case creation including data reading,
model creation and optimization) using the given modeltype, optimizer, casedata, and name 
of the folder containing the input data.
"""
function run_model(model, optimizer, folder, casedata)
    case = create_case(model, folder, casedata)
        
    m = EnergyModelsGeography.create_model(case, model)
    
    set_optimizer(m, optimizer)
    optimize!(m)
    return m,case
end

"""
    create_case(modeltype, folder, casedata)

The function is used to create an instance of the case to be run using the given modeltype,
casedata and name of the folder containing the input data.
The case returned contains the nodes, links products, timestructure and global data
(and can contain more depending on the package used (e.g.: Areas with EnergyModelsGeography.jl))
"""
function create_case(modeltype, folder, casedata)

    # Define the different resources
    products = read_resources(folder, casedata.Storyline)

    # Creation of a dictionary with entries of 0. for all resources
    𝒫₀ = Dict(k  => 0 for k ∈ products)
    # Creation of a dictionary with entries of 0. for all emission resources
    𝒫ᵉᵐ₀ = Dict(k  => 0. for k ∈ products if typeof(k) == ResourceEmit{Float64})

    transmission_modes = read_TransmissionModes(folder, casedata, modeltype, products)

    areas, nodes, links = create_areas_nodes_links(folder, casedata, modeltype, products)
    transmission = create_transmissions(casedata, areas, transmission_modes, modeltype)
    global_data = casedata.GlobalData

    case = Dict(
        :areas          => areas,
        :transmission   => transmission,
        :nodes          => nodes,
        :links          => links,
        :products       => products,
        :T              => casedata.T,
        :global_data    => global_data,
    )

    return case
end

"""
    read_TransmissionModes(folder, casedata, modeltype::EnergyModel, products)

The function reads the transmisison modes from TransmissionModes.yml in the given folder
and subfolder and creates the julia object from `EnergyModelsGeography.jl`.
"""
function read_TransmissionModes(folder, casedata, modeltype::EnergyModel, products)
    data = YAML.load_file(joinpath(folder, "TransmissionModes.yml"))

    transmissionmodes = EnergyModelsGeography.TransmissionMode[]
    i = 1
    for tm ∈ unique([t for ts ∈ casedata.Case_desc.Transmissions for t ∈ ts["Modes"]])
        if haskey(data, tm) # also possible to remove data_def and use @isdefined(data), must check performance
            push!(
                transmissionmodes,
                create_single_tm(
                    TMTypes[data[tm]["Type"]],
                    modeltype,
                    tm,
                    data[tm],
                    casedata.T,
                    products,
                    casedata.Storyline,
                    casedata.Case
                )
            )
        else 
            error("$(tm) not found in input data files.")
        end
        i += 1
    end

    return transmissionmodes
end

"""
    create_single_tm(tmtype, modeltype::EnergyModel, tmname, tm, T::TimeStructure, products, storyline::StorylineType, case)

The function create an instance of a single `TransmissionMode`. 
"""
function create_single_tm(
    tmtype::Type{EnergyModelsGeography.RefStatic},
    modeltype::EnergyModel,
    tmname,
    tm,
    T::TimeStructure,
    products,
    storyline::StorylineType,
    case
)
    tmp = EnergyModelsGeography.RefStatic(
        tmname,
        product_tm(tm["Resource"], products),
        timeprofile(input_shape(tm["Trans_cap"]), T),
        timeprofile(input_shape(tm["Trans_loss"]), T),
        timeprofile(input_shape(tm["Opex_var"]), T),
        timeprofile(input_shape(tm["Opex_fixed"]), T),
        tm["Directions"],
        create_extra_data_trans(tm,tmtype,modeltype,T)
    )
    
    return tmp
end

function create_single_tm(
    tmtype::Type{EnergyModelsGeography.RefDynamic},
    modeltype::EnergyModel,
    tmname,
    tm,
    T::TimeStructure,
    products,
    storyline::StorylineType,
    case
)
    tmp = EnergyModelsGeography.RefDynamic(
        tmname,
        product_tm(tm["Resource"], products),
        timeprofile(input_shape(tm["Trans_cap"]), T),
        timeprofile(input_shape(tm["Trans_loss"]), T),
        timeprofile(input_shape(tm["Opex_var"]), T),
        timeprofile(input_shape(tm["Opex_fixed"]), T),
        tm["Directions"],
        create_extra_data_trans(tm,tmtype,modeltype,T)
    )
    
    return tmp
end

function create_single_tm(
    tmtype::Type{EnergyModelsGeography.PipeSimple},
    modeltype::EnergyModel,
    tmname,
    tm,
    T::TimeStructure,
    products,
    storyline::StorylineType,
    case,
)
    tmp = EnergyModelsGeography.PipeSimple(
        tmname,
        product_tm(tm["Inlet"], products),
        product_tm(tm["Outlet"], products),
        product_tm(tm["Consuming"], products),
        timeprofile(input_shape(tm["Consumption_rate"]), T),
        timeprofile(input_shape(tm["Trans_cap"]), T),
        timeprofile(input_shape(tm["Trans_loss"]), T),
        timeprofile(input_shape(tm["Opex_var"]), T),
        timeprofile(input_shape(tm["Opex_fixed"]), T),
        init_dir(tm["Directions"]),
        create_extra_data_trans(tm,tmtype,modeltype,T)
    )
    
    return tmp
end

function create_single_tm(
    tmtype::Type{EnergyModelsGeography.PipeLinepackSimple},
    modeltype::EnergyModel,
    tmname,
    tm,
    T::TimeStructure,
    products,
    storyline::StorylineType,
    case,
)
    tmp = EnergyModelsGeography.PipeLinepackSimple(
        tmname,
        product_tm(tm["Inlet"], products),
        product_tm(tm["Outlet"], products),
        product_tm(tm["Consuming"], products),
        timeprofile(input_shape(tm["Consumption_rate"]), T),
        timeprofile(input_shape(tm["Trans_cap"]), T),
        timeprofile(input_shape(tm["Trans_loss"]), T),
        timeprofile(input_shape(tm["Opex_var"]), T),
        timeprofile(input_shape(tm["Opex_fixed"]), T),
        tm["Linepack_energy_share"],
        init_dir(tm["Directions"]),
        create_extra_data_trans(tm,tmtype,modeltype,T)
    )
    
    return tmp
end

"""
    create_areas_nodes_links(folder,casedata,modeltype::EnergyModel,products)

The function creates all the area, nodes and links as described in the `GeoCaseDesc`.
It reads the technology data from Technology.yml in the given folder and subfolders. 
"""
function create_areas_nodes_links(folder, casedata, modeltype::EnergyModel, products)
    data = YAML.load_file(joinpath(folder, "Technologies.yml"))

    nodes = EMB.Node[]
    links = EMB.Link[]
    areas = EnergyModelsGeography.Area[]
    area_names = [x for x ∈ keys(casedata.Case_desc.Areas)]

    for i ∈ 1:length(casedata.Case_desc.Areas)
        sub_nodes = create_nodes(i, casedata, data, modeltype, products)
        sub_links = create_links(sub_nodes)
        area = area_names[i]
        push!(
            areas,
            create_single_area(AreaTypes[casedata.Case_desc.Areas[area]["Type"]],modeltype, area, casedata.T,
            products, i, casedata.Storyline, casedata.Case, casedata,sub_nodes[1])
        )
        append!(nodes, sub_nodes)
        append!(links, sub_links)
    end

    return areas, nodes, links
end

function create_single_area(areatype::Type{EnergyModelsGeography.RefArea},
    modeltype::EnergyModel,
    area,
    T::TimeStructure,
    products,
    i,
    storyline::StorylineType,
    case,
    casedata,
    an)
    return EnergyModelsGeography.RefArea(
        i,
        area,
        casedata.Case_desc.Areas[area]["Lon"],
        casedata.Case_desc.Areas[area]["Lat"],
        an)
end

function create_single_area(areatype::Type{EnergyModelsGeography.LimitedExchangeArea},
    modeltype::EnergyModel,
    area,
    T::TimeStructure,
    products,
    i,
    storyline::StorylineType,
    case,
    casedata,
    an)
    return EnergyModelsGeography.LimitedExchangeArea(
        i,
        area,
        casedata.Case_desc.Areas[area]["Lon"],
        casedata.Case_desc.Areas[area]["Lat"],
        an,
        resource_dict(Dict(k => timeprofile(v,T)  for (k,v) ∈ pairs(casedata.Case_desc.Areas[area]["Exchange_limit"])), products))
end

"""
    create_nodes(i, casedata, data_def, data, default_data, modeltype::EnergyModel, products)

The function handles the creation of the nodes for a given area i based on the input data given. 
"""
function create_nodes(i, casedata, data, modeltype::EnergyModel, products)
    nodes = Array{EnergyModelsBase.Node}([
        GenAvailability(parse(Int,"$i"*"1"), Dict(k  => 0 for k ∈ products), Dict(k  => 0 for k ∈ products))
    ])

    j = 2
    for tech ∈ casedata.Case_desc.Techs[[x for x ∈ keys(casedata.Case_desc.Areas)][i]]
        if haskey(data, tech) 
            push!(
                nodes,
                create_single_node(
                    Types[data[tech]["Type"]],
                    modeltype,
                    data[tech],
                    casedata.T,
                    products,
                    parse(Int,"$i"*"$j"),
                    casedata.Storyline,
                    casedata.Case,
                )
            )
        else 
            error("$(tech) not found in input data files.")
        end
        j += 1
    end

    return nodes
end

"""
    create_transmissions(casedata, areas, transmissionmodes, modeltype::EnergyModel)

The function handles the creation of the transmission based on the case description and transmission modes.
"""
function create_transmissions(casedata, areas, transmissionmodes, modeltype::EnergyModel)
    transmissions = EnergyModelsGeography.Transmission[]
    for t ∈ casedata.Case_desc.Transmissions
        push!(
            transmissions,
            EnergyModelsGeography.Transmission(
                to_area(t["From"], areas),
                to_area(t["To"], areas),
                [to_modes(x, transmissionmodes) for x ∈ t["Modes"]],
            )
        )
    end

    return transmissions
end

"""
    create_extra_data_trans(transmission, transmissionmodes, modeltype::EnergyModel,T::TimeStructure)

The function is used to create the extra data of a transmission line when using additional packages.
"""
function create_extra_data_trans(transmission,transmissionmodes,modeltype::EnergyModel,T::TimeStructure)
    return [EnergyModelsBase.EmptyData()]
end

function read_CaseDesc(folder, name, storyline::StorylineType) 
    data = YAML.load_file(joinpath(folder, "$(name).yml"))

    return GeoCaseDesc(copy(data["Areas"]), copy(data["Techs"]), copy(data["Transmissions"]))
end

function create_casedata(folder, storyline::StorylineType, case_desc_file, case, T)

    merge_folder=joinpath(folder,"Merged","$(String(nameof(typeof(case))))_$(storyline.Name)")
    if !isdir(merge_folder)
        mkdir(merge_folder)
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
    merge_inputs(folder, storyline, case, "TransmissionModes.yml")


    return casedata, products, merge_folder
end