function EMInp.create_modeltype(
    type::Type{RecHorOperationalModel},
    dir_data::String,
    dir_dest::String,
    𝒫::Vector{<:Resource},
    𝒯::TimeStructure,
    storyline::AbstractStoryline,
)
    # Read the global data and create the modeltype
    data = YAML.load_file(joinpath(dir_dest, "global_data.yml"))
    co2_name = haskey(data, "co2_instance") ? data["co2_instance"] : "CO2"
    return RecHorOperationalModel(
        resource_dict(Dict(data["emission_limit"]), 𝒫, 𝒯, dir_data),
        resource_dict(Dict(data["emission_price"]), 𝒫, 𝒯, dir_data),
        match_resource(co2_name, 𝒫),
    )
end

"""
    EMInp.create_case(casedata::CaseData{<:FVCaseDesc}, modeltype::EnergyModel)

Returns an instance of [`Case`](@extref EnergyModelsBase.Case) for the legacy case
description [`FVCaseDesc`](@ref EMInp.FVCaseDesc). The case description is converted to an
`ElementCaseDesc` with a `NodeLinkDesc` and a [`FutureValueDesc`](@ref).

!!! warning "Deprecated"
    The method is deprecated and will be removed in the next breaking release. Methods
    dispatching on the legacy case descriptions should be changed to dispatch on
    `CaseData{ElementCaseDesc}` or to `create_elements`.
"""
function EMInp.create_case(casedata::CaseData{<:FVCaseDesc}, modeltype::EnergyModel)
    Base.depwarn(
        "`FVCaseDesc` is deprecated. Use an `ElementCaseDesc` instead.",
        :create_case,
    )
    desc = case_desc(casedata)
    elements = AbstractElementDesc[
        NodeLinkDesc(get_nodes(desc), get_links(desc)),
        FutureValueDesc(get_future_value(desc)),
    ]
    return EMInp.create_case(CaseData(casedata, ElementCaseDesc(elements)), modeltype)
end

"""
    EMInp.create_element_desc(
        desc_type::Type{FutureValueDesc},
        data::Dict,
        casetype::EMInp.AbstractInputCase,
        storyline::AbstractStoryline,
    )

Returns a [`FutureValueDesc`](@ref) from the key `"future_values"` of the loaded merged
case file, loaded in `data`.
"""
EMInp.create_element_desc(
    desc_type::Type{FutureValueDesc},
    data::Dict,
    casetype::EMInp.AbstractInputCase,
    storyline::AbstractStoryline,
) = FutureValueDesc(copy(data["future_values"]))

"""
    EMInp.create_elements(
        desc::FutureValueDesc,
        𝒳ᵛᵉᶜ::Vector{Vector},
        casedata::AbstractCaseData,
        modeltype::EnergyModel,
    )

Returns the vector of `FutureValue`s `𝒱` and the corresponding couplings of the
[`FutureValueDesc`](@ref) `desc`. The `Node`s are extracted from the already created element
vectors `𝒳ᵛᵉᶜ`.
"""
function EMInp.create_elements(
    desc::FutureValueDesc,
    𝒳ᵛᵉᶜ::Vector{Vector},
    casedata::AbstractCaseData,
    modeltype::EnergyModel,
)
    𝒱, 𝒱_𝒳 = create_future_values(get_nodes(𝒳ᵛᵉᶜ), casedata, desc, modeltype)
    return Vector[𝒱], 𝒱_𝒳
end

"""
    EMInp.create_input_files(
        case::Case,
        modeltype::RecHorOperationalModel,
        folder::String;
        kwargs...,
    )

Writing input files is not implemented for a `RecHorOperationalModel` and throws an
`ArgumentError`.
"""
function EMInp.create_input_files(
    case::Case,
    modeltype::RecHorOperationalModel,
    folder::String;
    kwargs...,
)
    throw(
        ArgumentError(
            "Writing input files is not implemented for the model type " *
            "`RecHorOperationalModel`.",
        ),
    )
end
