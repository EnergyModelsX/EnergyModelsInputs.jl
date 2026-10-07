
"""
    EMInp.create_casedesc(data::Dict, casetype::AbstractGeoInputCase, storyline::AbstractStoryline)

Returns a [`GeoCaseDesc`](@ref) object containing the areas and transmissions data based on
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
    data_areas = copy(data["areas"])
    data_transmissions = copy(data["transmissions"])

    if haskey(data, "future_values")
        return FVGeoCaseDesc(data_areas, data_transmissions, copy(data["future_values"]))
    else
        return GeoCaseDesc(data_areas, data_transmissions)
    end
end

"""
    EMInp.create_element_desc(
        desc_type::Type{AreaTransDesc},
        data::Dict,
        casetype::EMInp.AbstractInputCase,
        storyline::AbstractStoryline,
    )

Returns an [`AreaTransDesc`](@ref) from the keys `"areas"` and `"transmissions"` of the
loaded merged case file, loaded in `data`. Both keys are required, as
`EnergyModelsGeography` requires areas and transmission corridors. A missing key results in
an `ArgumentError`.
"""
function EMInp.create_element_desc(
    desc_type::Type{AreaTransDesc},
    data::Dict,
    casetype::EMInp.AbstractInputCase,
    storyline::AbstractStoryline,
)
    for key ∈ ["areas", "transmissions"]
        haskey(data, key) || throw(
            ArgumentError(
                "The case file does not include the key `$(key)`. Geography cases " *
                "require both areas (`areas`) and transmission corridors (`transmissions`).",
            ),
        )
    end
    return AreaTransDesc(data)
end

"""
    EMInp.create_elements(
        desc::AreaTransDesc,
        𝒳ᵛᵉᶜ::Vector{Vector},
        casedata::AbstractCaseData,
        modeltype::EnergyModel,
    )

Returns the vectors of `AbstractElement`s and the couplings of the
[`AreaTransDesc`](@ref) `desc`.

The nodes (`𝒩`), links (`ℒ`), areas (`𝒜`), and
[`Transmission`](@extref EnergyModelsGeography area_mode-trans_corr) corridors (`ℒᵗʳᵃⁿˢ`)
are returned with the couplings `[get_nodes, get_links]` and
`[get_areas, get_transmissions]`. The nodes and links of each area are created through a
`NodeLinkDesc` with the area id as prefix.
"""
function EMInp.create_elements(
    desc::AreaTransDesc,
    𝒳ᵛᵉᶜ::Vector{Vector},
    casedata::AbstractCaseData,
    modeltype::EnergyModel,
)
    # Instantiate the vectors
    𝒩 = EMB.Node[]
    ℒ = Link[]
    𝒜 = Area[]
    ℒᵗʳᵃⁿˢ = Transmission[]

    for (area_id, area_data) ∈ get_areas(desc)
        # Create the technologies and links within the area
        𝒩ᵃ, ℒᵃ = EMInp.create_node_links(
            "$(area_id)_",
            casedata,
            NodeLinkDesc(area_data),
            desc,
            modeltype,
        )
        append!(𝒩, 𝒩ᵃ)
        append!(ℒ, ℒᵃ)

        # Add the new area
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
    end

    for (id_t, corr_data) ∈ get_transmissions(desc)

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
                    casedata,
                    EMInp.storyline(casedata),
                    modeltype,
                ),
            )
        end

        # Create the transmission corridor
        push!(ℒᵗʳᵃⁿˢ, Transmission(area_from, area_to, ℳ))
    end

    couplings = Vector{Function}[[get_nodes, get_links], [get_areas, get_transmissions]]
    return Vector[𝒩, ℒ, 𝒜, ℒᵗʳᵃⁿˢ], couplings
end

"""
    EMInp.create_case(casedata::CaseData{<:AbstractGeoCaseDesc}, modeltype::EnergyModel)

Returns an instance of [`Case`](@extref EnergyModelsBase.Case) for the legacy case
description [`GeoCaseDesc`](@ref). The case description is converted to an
`ElementCaseDesc` with an [`AreaTransDesc`](@ref).
"""
function EMInp.create_case(
    casedata::CaseData{<:AbstractGeoCaseDesc},
    modeltype::EnergyModel,
)
    desc = EMInp.case_desc(casedata)
    elements = AbstractElementDesc[AreaTransDesc(get_areas(desc), get_transmissions(desc))]
    return EMInp.create_case(CaseData(casedata, ElementCaseDesc(elements)), modeltype)
end

"""
    EMInp.create_availability_links(
        prefix::String,
        casedata::AbstractCaseData,
        parent::AreaTransDesc,
        𝒩::Vector{<:EMB.Node},
        𝒩ᵃᵛ::Vector{<:EMB.Node},
        𝒫ᵈⁱʳ::Vector{<:Resource},
    )
    EMInp.create_availability_links(
        prefix::String,
        casedata::CaseData{<:AbstractGeoCaseDesc},
        𝒩::Vector{<:EMB.Node},
        𝒩ᵃᵛ::Vector{<:EMB.Node},
        𝒫ᵈⁱʳ::Vector{<:Resource},
    )

If the nodes are created within an area, that is the `parent` is an
[`AreaTransDesc`](@ref), the function returns the complete set of nodes `𝒩` within a given
area and the links between the [`Availability`](@extref EnergyModelsBase.Availability) node
to `Node`s without specified `Link`s.

If no [`Availability`](@extref EnergyModelsBase.Availability) node is specified in the input
data, it creates a [`GeoAvailability`](@extref EnergyModelsGeography.GeoAvailability) with
the resources required based on the specified links and the transmission corridors of the
`parent`.

The method for the legacy case description [`GeoCaseDesc`](@ref) calls the method with an
[`AreaTransDesc`](@ref) as `parent`.
"""
function EMInp.create_availability_links(
    prefix::String,
    casedata::AbstractCaseData,
    parent::AreaTransDesc,
    𝒩::Vector{<:EMB.Node},
    𝒩ᵃᵛ::Vector{<:EMB.Node},
    𝒫ᵈⁱʳ::Vector{<:Resource},
)
    # Identify the resources in the availability links
    𝒫ᵃᵛ = Resource[]
    for n ∈ 𝒩ᵃᵛ
        has_output(n) && append!(𝒫ᵃᵛ, outputs(n))
        has_input(n) && append!(𝒫ᵃᵛ, inputs(n))
    end

    # Find all resources exchanged with the area
    area_id = prefix[1:end-1]
    𝒫 = get_products(casedata)
    𝒫ᶠˡᵒʷ = Resource[]
    area = get_areas(parent)[area_id]
    area_name = haskey(area, "name") ? area["name"] : area_id
    for transmission ∈ values(get_transmissions(parent))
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
        n_av = GeoAvailability("$(prefix)" * "availability", 𝒫)
        𝒩, ℒᵃᵛ = EMInp.create_availability_links(push!(𝒩, n_av), 𝒩ᵃᵛ, n_av)
    end
    return  𝒩, ℒᵃᵛ
end
function EMInp.create_availability_links(
    prefix::String,
    casedata::CaseData{<:AbstractGeoCaseDesc},
    𝒩::Vector{<:EMB.Node},
    𝒩ᵃᵛ::Vector{<:EMB.Node},
    𝒫ᵈⁱʳ::Vector{<:Resource},
)
    parent = AreaTransDesc(get_areas(casedata), get_transmissions(casedata))
    return EMInp.create_availability_links(prefix, casedata, parent, 𝒩, 𝒩ᵃᵛ, 𝒫ᵈⁱʳ)
end
