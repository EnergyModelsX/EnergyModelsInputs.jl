
"""
    EMInp.create_casedesc(data::Dict, casetype::AbstractGeoInputCase, storyline::AbstractStoryline)

Returns a [`GeoCaseDesc`](@ref) object containing the areas and tranmissions data based on
the loaded merged case file, loaded in `data`.

# Arguments
- `data::Dict` is the data loaded from the merged YAML file.
- `casetype::AbstractGeoInputCase` is the geographical input case.
"""
function EMInp.create_casedesc(
    data::Dict,
    casetype::AbstractGeoInputCase,
    storyline::AbstractStoryline,
)
    return GeoCaseDesc(copy(data["areas"]), copy(data["transmissions"]))
end

"""
    create_areas_nodes_links(casedata::CaseData{GeoCaseDesc}, modeltype::EnergyModel)

Returns all the areas (𝒜), nodes (𝒩), and links (ℒ) described in the `CaseData`
`casedata`.
"""
function create_areas_nodes_links(casedata::CaseData{GeoCaseDesc}, modeltype::EnergyModel)
    # Instantiate the vectors
    𝒩 = EMB.Node[]
    ℒ = Link[]
    𝒜 = Area[]

    for (area_id, area_data) ∈ get_areas(casedata)
        # Create the case description for the technologies and links within the area
        area_case_desc = EMInp.create_casedesc(area_data)

        # Create both the individual nodes and direct links
        𝒩ᵃ = EMInp.create_nodes("$(area_id)_", casedata, area_case_desc, modeltype)
        ℒᵈⁱʳ, 𝒩ᵈⁱʳ, 𝒫ᵈⁱʳ = EMInp.create_links(𝒩ᵃ, casedata, area_case_desc, modeltype)

        # Add the availability node, if necessary
        n_av = filter(n -> isa(n, Availability), 𝒩ᵃ)
        𝒩ᵃᵛ = setdiff(𝒩ᵃ, vcat(𝒩ᵈⁱʳ, n_av))
        if isempty(n_av)
            𝒩ᵃ, ℒᵃᵛ  = EMInp.create_availability_links(casedata, 𝒩ᵃ, 𝒩ᵃᵛ, 𝒫ᵈⁱʳ, area_id)
        else
            𝒩ᵃ, ℒᵃᵛ = EMInp.create_availability_links(𝒩ᵃ, 𝒩ᵃᵛ, n_av[1])
        end
        ℒᵃ = vcat(ℒᵈⁱʳ, ℒᵃᵛ)
        push!(
            𝒜,
            create_single_area(
                AREA_MAP[area_data["type"]],
                ("id" ∈ keys(area_data) ? area_data["id"] : area_id),
                ("name" ∈ keys(area_data) ? area_data["name"] : area_id),
                area_data,
                filter(n -> isa(n, Availability), 𝒩ᵃ)[1],
                casedata,
                EMInp.storyline(casedata),
                modeltype,
            ),
        )
        append!(𝒩, 𝒩ᵃ)
        append!(ℒ, ℒᵃ)
    end

    return 𝒜, 𝒩, ℒ
end

"""
    create_transmissions(case_data::CaseData{GeoCaseDesc}, areas::Vector{<:Area}, modeltype::EnergyModel)

Returns all [`Transmission`](@extref EnergyModelsGeography area_mode-trans_corr) corridors
of the case.
"""
function create_transmissions(
    case_data::CaseData{GeoCaseDesc},
    𝒜::Vector{<:Area},
    modeltype::EnergyModel,
)
    # Instantiate the vector
    ℒᵗʳᵃⁿˢ = Transmission[]

    for (id_t, corr_data) ∈ get_transmissions(case_data)

        # Calculate the distance between the areas
        area_from = match_area(corr_data["from"], 𝒜)
        area_to = match_area(corr_data["to"], 𝒜)
        earth_radius = 6372.8
        dist = haversine(
            (area_from.lon, area_from.lat),
            (area_to.lon, area_to.lat),
            earth_radius,
        )
        dist = round(dist; digits=4)

        # Create the transmission modes of the corridors
        ℳ = TransmissionMode[]
        for (id_tm, mode_data) ∈ deepcopy(corr_data["modes"])
            # Calculate the distance factor and update the required values
            dist_fact = get_distance_factor(mode_data, dist)
            update_values!(mode_data, dist_fact)

            # Create the individual transmission mode
            push!(
                ℳ,
                create_single_transmission_mode(
                    TRANSMODE_MAP[mode_data["type"]],
                    "$(corr_data["from"])_$(corr_data["to"])-$(mode_data["name"])",
                    mode_data,
                    dist_fact,
                    case_data,
                    EMInp.storyline(case_data),
                    modeltype,
                ),
            )
        end

        # Create the transmission corridor
        push!(ℒᵗʳᵃⁿˢ, Transmission(area_from, area_to, ℳ))
    end

    return ℒᵗʳᵃⁿˢ
end

function EMInp.create_case(modeltype::EnergyModel, case_data::CaseData{GeoCaseDesc})
    # Create (or extract) the individual entries for the `Case` type
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    𝒜, 𝒩, ℒ = create_areas_nodes_links(case_data, modeltype)
    ℒᵗʳᵃⁿˢ = create_transmissions(case_data, 𝒜, modeltype)

    return Case(
        𝒯,
        𝒫,
        [𝒩, ℒ, 𝒜, ℒᵗʳᵃⁿˢ],
        [[get_nodes, get_links], [get_areas, get_transmissions]],
    )
end

"""
    EMInp.create_availability_links(
        casedata::CaseData{GeoCaseDesc},
        𝒩::Vector{<:EMB.Node},
        𝒩ᵃᵛ::Vector{<:EMB.Node},
        𝒫ᵈⁱʳ::Vector{<:Resource},
        area_id::String,
    )

If the model includes `EnergyModelsGeography` through specifying a [`GeoBaseCase`](@ref),
the function returns the complete set of nodes `𝒩` within a given area and the links between
the [`Availability`](@extref EnergyModelsBase.Availability) node to `Node`s without
specified `Link`s.

If no [`Availability`](@extref EnergyModelsBase.Availability) node is specified in the input
data, it creates a [`GeoAvailability`](@extref EnergyModelsGeography.GeoAvailability) with
the resources required based on the specified links and transmission corridors.
"""
function EMInp.create_availability_links(
    casedata::CaseData{GeoCaseDesc},
    𝒩::Vector{<:EMB.Node},
    𝒩ᵃᵛ::Vector{<:EMB.Node},
    𝒫ᵈⁱʳ::Vector{<:Resource},
    area_id::String,
)
    # Identify the reessources in the availability links
    𝒫ᵃᵛ = Resource[]
    for n ∈ 𝒩ᵃᵛ
        has_output(n) && append!(𝒫ᵃᵛ, outputs(n))
        has_input(n) && append!(𝒫ᵃᵛ, inputs(n))
    end

    # Find all resources exchanged with the area
    𝒫 = get_products(casedata)
    𝒫ᶠˡᵒʷ = Resource[]
    area = get_areas(casedata)[area_id]
    area_name = haskey(area, "name") ? area["name"] : area_id
    for transmission ∈ values(get_transmissions(casedata))
        if area_name == transmission["to"]
            for mode_data ∈ values(transmission["modes"])
                mode_type = TRANSMODE_MAP[mode_data["type"]]
                append!(𝒫ᶠˡᵒʷ, get_outlet_resources(mode_type, mode_data, 𝒫))
            end
        elseif area_name == transmission["from"]
            for mode_data ∈ values(transmission["modes"])
                mode_type = TRANSMODE_MAP[mode_data["type"]]
                append!(𝒫ᶠˡᵒʷ, get_inlet_resources(mode_type, mode_data, 𝒫))
            end
        end
    end

    # Identify whether the availability node is needed and create it in this case
    𝒫 = unique(vcat(𝒫ᵈⁱʳ, 𝒫ᵃᵛ, 𝒫ᶠˡᵒʷ))
    if isempty(𝒫)
        ℒᵃᵛ = Link[]
    else
        n_av = GeoAvailability("$(area_id)_availability", 𝒫)
        𝒩, ℒᵃᵛ = EMInp.create_availability_links(push!(𝒩, n_av), 𝒩ᵃᵛ, n_av)
    end
    return  𝒩, ℒᵃᵛ
end
