function CEM.run_model(model, optimizer, folder, casedata::CaseDataGeo)
    case = CEM.create_case(model, folder, casedata)

    m = EMG.create_model(case, model)

    set_optimizer(m, optimizer)
    optimize!(m)
    return m, case
end

function CEM.create_case(modeltype, folder, casedata::CaseDataGeo)

    # Define the different resources
    𝒫 = read_resources(folder, CEM.storyline(casedata))
    ℳ = read_transmission_modes(folder, casedata, modeltype, 𝒫)
    𝒜, 𝒩, ℒ = create_areas_nodes_links(folder, casedata, modeltype, 𝒫)
    transmission = create_transmissions(casedata, 𝒜, ℳ, modeltype)
    model_data = CEM.global_data(casedata)

    case = Dict(
        :areas => 𝒜,
        :transmission => transmission,
        :nodes => 𝒩,
        :links => ℒ,
        :products => 𝒫,
        :T => CEM.time_structure(casedata),
        :global_data => model_data,
    )

    return case
end

"""
    read_transmission_modes(folder, casedata, modeltype::EnergyModel, 𝒫)

The function reads the transmisison modes from TransmissionModes.yml in the given folder
and subfolder and creates the julia object from `jl`.
"""
function read_transmission_modes(folder, casedata, modeltype::EnergyModel, 𝒫)
    data = YAML.load_file(joinpath(folder, "TransmissionModes.yml"))

    transmission_modes = TransmissionMode[]
    i = 1
    for tm ∈ unique([t for 𝒯 ∈ transmissions(casedata) for t ∈ 𝒯["Modes"]])
        if haskey(data, tm) # also possible to remove data_def and use @isdefined(data), must check performance
            push!(
                transmission_modes,
                create_single_tm(
                    TRANSMODE_MAP[data[tm]["Type"]],
                    modeltype,
                    tm,
                    data[tm],
                    CEM.time_structure(casedata),
                    𝒫,
                    CEM.storyline(casedata),
                    CEM.case(casedata),
                ),
            )
        else
            error("$(tm) not found in input data files.")
        end
        i += 1
    end

    return transmission_modes
end

"""
    create_single_tm(tmtype, modeltype::EnergyModel, tmname, tm, T::TimeStructure, 𝒫, storyline::AbstractStoryline, case)

The function create an instance of a single `TransmissionMode`.
"""
function create_single_tm(
    tmtype::Type{RefStatic},
    modeltype::EnergyModel,
    tmname,
    tm,
    T::TimeStructure,
    𝒫,
    storyline::CEM.AbstractStoryline,
    case,
)
    tmp = RefStatic(
        tmname,
        product_tm(tm["Resource"], 𝒫),
        CEM.time_profile(tm["Trans_cap"], T),
        CEM.time_profile(tm["Trans_loss"], T),
        CEM.time_profile(tm["Opex_var"], T),
        CEM.time_profile(tm["Opex_fixed"], T),
        tm["Directions"],
        CEM.create_extra_data(tm, tmtype, modeltype, T),
    )

    return tmp
end

function create_single_tm(
    tmtype::Type{RefDynamic},
    modeltype::EnergyModel,
    tmname,
    tm,
    T::TimeStructure,
    𝒫,
    storyline::CEM.AbstractStoryline,
    case,
)
    tmp = RefDynamic(
        tmname,
        product_tm(tm["Resource"], 𝒫),
        CEM.time_profile(tm["Trans_cap"], T),
        CEM.time_profile(tm["Trans_loss"], T),
        CEM.time_profile(tm["Opex_var"], T),
        CEM.time_profile(tm["Opex_fixed"], T),
        tm["Directions"],
        CEM.create_extra_data(tm, tmtype, modeltype, T),
    )

    return tmp
end

function create_single_tm(
    tmtype::Type{PipeSimple},
    modeltype::EnergyModel,
    tmname,
    tm,
    T::TimeStructure,
    𝒫,
    storyline::CEM.AbstractStoryline,
    case,
)
    tmp = PipeSimple(
        tmname,
        product_tm(tm["Inlet"], 𝒫),
        product_tm(tm["Outlet"], 𝒫),
        product_tm(tm["Consuming"], 𝒫),
        CEM.time_profile(tm["Consumption_rate"], T),
        CEM.time_profile(tm["Trans_cap"], T),
        CEM.time_profile(tm["Trans_loss"], T),
        CEM.time_profile(tm["Opex_var"], T),
        CEM.time_profile(tm["Opex_fixed"], T),
        init_dir(tm["Directions"]),
        CEM.create_extra_data(tm, tmtype, modeltype, T),
    )

    return tmp
end

function create_single_tm(
    tmtype::Type{PipeLinepackSimple},
    modeltype::EnergyModel,
    tmname,
    tm,
    T::TimeStructure,
    𝒫,
    storyline::CEM.AbstractStoryline,
    case,
)
    tmp = PipeLinepackSimple(
        tmname,
        product_tm(tm["Inlet"], 𝒫),
        product_tm(tm["Outlet"], 𝒫),
        product_tm(tm["Consuming"], 𝒫),
        CEM.time_profile(tm["Consumption_rate"], T),
        CEM.time_profile(tm["Trans_cap"], T),
        CEM.time_profile(tm["Trans_loss"], T),
        CEM.time_profile(tm["Opex_var"], T),
        CEM.time_profile(tm["Opex_fixed"], T),
        tm["Linepack_energy_share"],
        init_dir(tm["Directions"]),
        CEM.create_extra_data(tm, tmtype, modeltype, T),
    )

    return tmp
end

"""
    create_areas_nodes_links(folder,casedata,modeltype::EnergyModel,𝒫)

The function creates all the areas (𝒜), nodes (𝒩), and links (ℒ) as described in `GeoCaseDesc`.
It reads the technology data from `Technology.yml` in the given folder and subfolders.
"""
function create_areas_nodes_links(folder, casedata, modeltype::EnergyModel, 𝒫)
    data = YAML.load_file(joinpath(folder, "Technologies.yml"))

    𝒩 = EMB.Node[]
    ℒ = EMB.Link[]
    𝒜 = Area[]
    area_names = [x for x ∈ keys(areas(casedata))]

    for i ∈ 1:length(areas(casedata))
        sub_nodes = CEM.create_nodes(i, casedata, data, modeltype, 𝒫)
        sub_links = CEM.create_links(sub_nodes)
        area = area_names[i]
        push!(
            𝒜,
            create_single_area(
                AREA_MAP[areas(casedata)[area]["Type"]],
                modeltype,
                area,
                CEM.time_structure(casedata),
                𝒫,
                i,
                CEM.storyline(casedata),
                CEM.case(casedata),
                casedata,
                sub_nodes[1],
            ),
        )
        append!(𝒩, sub_nodes)
        append!(ℒ, sub_links)
    end

    return 𝒜, 𝒩, ℒ
end

function create_single_area(
    areatype::Type{RefArea},
    modeltype::EnergyModel,
    area,
    T::TimeStructure,
    𝒫,
    i,
    storyline::CEM.AbstractStoryline,
    case,
    casedata,
    an,
)
    return RefArea(
        i,
        area,
        areas(casedata)[area]["Lon"],
        areas(casedata)[area]["Lat"],
        an,
    )
end

function create_single_area(
    areatype::Type{LimitedExchangeArea},
    modeltype::EnergyModel,
    area,
    T::TimeStructure,
    𝒫,
    i,
    storyline::CEM.AbstractStoryline,
    case,
    casedata,
    an,
)
    return LimitedExchangeArea(
        i,
        area,
        areas(casedata)[area]["Lon"],
        areas(casedata)[area]["Lat"],
        an,
        resource_dict(
            Dict(
                k => CEM.time_profile(v, T) for
                (k, v) ∈ pairs(areas(casedata)[area]["Exchange_limit"])
            ),
            𝒫,
        ),
    )
end

"""
    create_nodes(i, casedata, data_def, data, default_data, modeltype::EnergyModel, 𝒫)

The function handles the creation of the nodes for a given area i based on the input data given.
"""
function CEM.create_nodes(i, casedata, data, modeltype::EnergyModel, 𝒫)
    𝒩 = Array{EnergyModelsBase.Node}([
        GenAvailability(parse(Int, "$i" * "1"), 𝒫, 𝒫),
    ])

    j = 2
    for tech ∈ CEM.techs(casedata)[[x for x ∈ keys(areas(casedata))][i]]
        if haskey(data, tech)
            push!(
                𝒩,
                CEM.create_single_node(
                    CEM.NODE_MAP[data[tech]["Type"]],
                    modeltype,
                    data[tech],
                    CEM.time_structure(casedata),
                    𝒫,
                    parse(Int, "$i" * "$j"),
                    CEM.storyline(casedata),
                    CEM.case(casedata),
                ),
            )
        else
            error("$(tech) not found in input data files.")
        end
        j += 1
    end

    return 𝒩
end

"""
    create_transmissions(casedata, areas, transmission_modes, modeltype::EnergyModel)

The function handles the creation of the transmission based on the case description and transmission modes.
"""
function create_transmissions(casedata, areas, transmission_modes, modeltype::EnergyModel)
    ℒᵗʳᵃⁿˢ = Transmission[]
    for t ∈ transmissions(casedata)
        push!(
            ℒᵗʳᵃⁿˢ,
            Transmission(
                to_area(t["From"], areas),
                to_area(t["To"], areas),
                [to_modes(x, transmission_modes) for x ∈ t["Modes"]],
            ),
        )
    end

    return ℒᵗʳᵃⁿˢ
end

function read_CaseDescGeo(folder, name, storyline::CEM.AbstractStoryline)
    data = YAML.load_file(joinpath(folder, "$(name).yml"))

    return GeoCaseDesc(
        copy(data["Areas"]),
        copy(data["Techs"]),
        copy(data["Transmissions"]),
    )
end

function CEM.create_casedata_geo(
    folder,
    storyline::CEM.AbstractStoryline,
    case_desc_file,
    case,
    T,
)
    merge_folder =
        joinpath(folder, "Merged", "$(String(nameof(typeof(case))))_$(CEM.name(storyline))")
    if !isdir(merge_folder)
        mkpath(merge_folder)
    end

    CEM.merge_inputs(folder, storyline, case, "Resources.yml")
    𝒫 = read_resources(merge_folder, storyline)

    CEM.merge_inputs(folder, storyline, case, "Global_Data.yml")
    CEM.merge_inputs(folder, storyline, case, "$(case_desc_file).yml")
    casedata = CaseDataGeo(
        case,
        storyline,
        read_CaseDescGeo(merge_folder, "$(case_desc_file)", storyline),
        T,
        𝒫,
        CEM.read_globaldata(merge_folder, 𝒫, T, storyline),
        Dict("" => CEM.EmptyExtraCaseData()),
    )

    CEM.merge_inputs(folder, storyline, case, "Technologies.yml")
    CEM.merge_inputs(folder, storyline, case, "TransmissionModes.yml")

    return casedata, merge_folder
end
