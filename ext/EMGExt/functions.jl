
"""
    INP.create_casedesc(data::Dict, casetype::AbstractGeoInputCase, storyline::AbstractStoryline)

Returns a [`GeoCaseDesc`](@ref) object containing the areas and tranmissions data based on
the loaded merged case file, loaded in `data`.

# Arguments
- `data::Dict` is the data loaded from the merged YAML file.
- `casetype::AbstractGeoInputCase` is the geographical input case.
"""
function INP.create_casedesc(
    data::Dict,
    casetype::AbstractGeoInputCase,
    storyline::AbstractStoryline
)
    return GeoCaseDesc(copy(data["Areas"]), copy(data["Transmissions"]))
end

"""
    create_transmission_modes(casedata, modeltype::EnergyModel, 𝒜)

The function reads the transmisison modes from transmission_modes.yml in the given folder
and subfolder and creates the julia object from `jl`.
"""
function create_transmission_modes(casedata, modeltype::EnergyModel, 𝒜)
    transmission_modes = TransmissionMode[]
    for (id_t, t) ∈ get_transmissions(casedata)
        for (id_tm, tm) ∈ deepcopy(t["modes"])
            push!(
                transmission_modes,
                create_single_transmission_mode(
                    TRANSMODE_MAP[tm["type"]],
                    casedata,
                    "$(tm["name"])_$(t["from"])_$(t["to"])",
                    tm,
                    t,
                    𝒜,
                    INP.storyline(casedata),
                    modeltype,
                    INP.case(casedata),
                ),
            )
        end
    end

    return transmission_modes
end

"""
    create_areas_nodes_links(folder,casedata,modeltype::EnergyModel)

The function creates all the areas (𝒜), nodes (𝒩), and links (ℒ) as described in `GeoCaseDesc`.
"""
function create_areas_nodes_links(casedata, modeltype::EnergyModel)
    𝒩 = EMB.Node[]
    ℒ = EMB.Link[]
    𝒜 = Area[]

    for (area_name, area_data) ∈ get_areas(casedata)
        sub_nodes = INP.create_nodes(area_name, casedata, area_data, modeltype)
        avail = filter(n -> isa(n, Availability), sub_nodes)[1]
        sub_links =
            INP.create_links(sub_nodes, INP.create_casedesc(area_data), casedata, modeltype)
        push!(
            𝒜,
            create_single_area(
                AREA_MAP[area_data["type"]],
                casedata,
                ("id" ∈ keys(area_data) ? area_data["id"] : area_name),
                ("name" ∈ keys(area_data) ? area_data["name"] : area_name),
                area_data,
                avail,
                INP.storyline(casedata),
                modeltype,
                INP.case(casedata),
            ),
        )
        append!(𝒩, sub_nodes)
        append!(ℒ, sub_links)
    end

    return 𝒜, 𝒩, ℒ
end

""""
    create_nodes(i, casedata, data_def, data, default_data, modeltype::EnergyModel, 𝒫)

The function handles the creation of the nodes for a given area i based on the input data given.
"""
function INP.create_nodes(i, casedata::CaseData{GeoCaseDesc}, data, modeltype::EnergyModel)
    𝒩 = EMB.Node[]

    for (id, tech) ∈ data["techs"]
        push!(
            𝒩,
            INP.create_single_node(
                INP.NODE_MAP[tech["type"]],
                casedata,
                tech,
                "$(i)_$(id)",
                INP.storyline(casedata),
                modeltype,
                INP.case(casedata),
            ),
        )
    end

    if isempty(filter(n -> isa(n, Availability), 𝒩))
        push!(
            𝒩,
            GeoAvailability("$(i)_GeoAvailability", get_products(casedata)),
        )
    end

    return 𝒩
end

"""
    create_transmissions(casedata, areas, transmission_modes, modeltype::EnergyModel)

The function handles the creation of the transmission based on the case description and
transmission modes.
"""
function create_transmissions(casedata, areas, transmission_modes, modeltype::EnergyModel)
    ℒᵗʳᵃⁿˢ = Transmission[]
    for (id_t, t) ∈ get_transmissions(casedata)
        push!(
            ℒᵗʳᵃⁿˢ,
            Transmission(
                match_area(t["from"], areas),
                match_area(t["to"], areas),
                [
                    match_mode("$(v["name"])_$(t["from"])_$(t["to"])", transmission_modes)
                    for
                    (k, v) ∈ t["modes"]
                ],
            ),
        )
    end

    return ℒᵗʳᵃⁿˢ
end

function INP.create_case(modeltype::EnergyModel, casedata::CaseData{GeoCaseDesc})
    # Create (or extract) the individual entries for the `Case` type
    𝒯 = get_time_struct(casedata)
    𝒫 = get_products(casedata)
    𝒜, 𝒩, ℒ = create_areas_nodes_links(casedata, modeltype)
    ℳ = create_transmission_modes(casedata, modeltype, 𝒜)
    ℒᵗʳᵃⁿˢ = create_transmissions(casedata, 𝒜, ℳ, modeltype)

    return Case(
        𝒯,
        𝒫,
        [𝒩, ℒ, 𝒜, ℒᵗʳᵃⁿˢ],
        [[get_nodes, get_links], [get_areas, get_transmissions]],
    )
end
