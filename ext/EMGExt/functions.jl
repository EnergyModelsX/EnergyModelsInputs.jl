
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
    create_areas_nodes_links(case_data::CaseData{GeoCaseDesc}, modeltype::EnergyModel)

Returns all the areas (𝒜), nodes (𝒩), and links (ℒ) described in the `CaseData`
`case_data`.
"""
function create_areas_nodes_links(case_data::CaseData{GeoCaseDesc}, modeltype::EnergyModel)
    # Instantiate the vectors
    𝒩 = EMB.Node[]
    ℒ = Link[]
    𝒜 = Area[]

    for (area_id, area_data) ∈ get_areas(case_data)
        # Create the case description for the technologies and links within the area
        area_case_desc = EMInp.create_casedesc(area_data)

        # Create both the individual nodes and links as well as the area
        sub_nodes = EMInp.create_nodes(area_id, case_data, area_case_desc, modeltype)
        sub_links = EMInp.create_links(sub_nodes, case_data, area_case_desc, modeltype)
        push!(
            𝒜,
            create_single_area(
                AREA_MAP[area_data["type"]],
                ("id" ∈ keys(area_data) ? area_data["id"] : area_id),
                ("name" ∈ keys(area_data) ? area_data["name"] : area_id),
                area_data,
                filter(n -> isa(n, Availability), sub_nodes)[1],
                case_data,
                EMInp.storyline(case_data),
                modeltype,
            ),
        )
        append!(𝒩, sub_nodes)
        append!(ℒ, sub_links)
    end

    return 𝒜, 𝒩, ℒ
end

"""
    create_nodes(
        area_id,
        case_data::CaseData{GeoCaseDesc},
        case_desc::AbstractCaseDesc,
        modeltype::EnergyModel
    )

Returns a `Vector{Node}` consisting of all nodes in the specified `case_desc` for a
`CaseData{GeoCaseDesc}`. The `area_id` is added as prefix to the node id.

If no [`Availability`](@extref EnergyModelsBase.Availability) node is specified, it creates
a [`GeoAvailability`](@extref EnergyModelsGeography.GeoAvailability) node
"""
function EMInp.create_nodes(
    area_id,
    case_data::CaseData{GeoCaseDesc},
    case_desc::AbstractCaseDesc,
    modeltype::EnergyModel,
)
    # Instantiate the vector
    𝒩 = EMB.Node[]

    # Create all specified nodes
    for (id, node_data) ∈ get_nodes(case_desc)
        push!(
            𝒩,
            EMInp.create_single_node(
                EMInp.NODE_MAP[node_data["type"]],
                "$(area_id)_$(id)",
                node_data,
                case_data,
                EMInp.storyline(case_data),
                modeltype,
            ),
        )
    end
    # Create an availability node, if required
    if isempty(filter(n -> isa(n, Availability), 𝒩))
        push!(
            𝒩,
            GeoAvailability("$(area_id)_availability", get_products(case_data)),
        )
    end
    return 𝒩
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
        dist = round(dist; digits = 4)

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
