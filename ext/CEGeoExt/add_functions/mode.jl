
"""
    create_single_transmission_mode(tmtype, modeltype::EnergyModel, tmname, tm, T::TimeStructure, 𝒫, storyline::AbstractStoryline, case)

The function create an instance of a single `TransmissionMode`.
"""
function create_single_transmission_mode(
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
        time_profile(tm["Trans_cap"], T),
        time_profile(tm["Trans_loss"], T),
        time_profile(tm["Opex_var"], T),
        time_profile(tm["Opex_fixed"], T),
        tm["Directions"],
        CEM.create_extradatas(tm, tmtype, modeltype, T, 𝒫),
    )

    return tmp
end

function create_single_transmission_mode(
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
        time_profile(tm["Trans_cap"], T),
        time_profile(tm["Trans_loss"], T),
        time_profile(tm["Opex_var"], T),
        time_profile(tm["Opex_fixed"], T),
        tm["Directions"],
        CEM.create_extradatas(tm, tmtype, modeltype, T, 𝒫),
    )

    return tmp
end

function create_single_transmission_mode(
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
        time_profile(tm["Consumption_rate"], T),
        time_profile(tm["Trans_cap"], T),
        time_profile(tm["Trans_loss"], T),
        time_profile(tm["Opex_var"], T),
        time_profile(tm["Opex_fixed"], T),
        init_dir(tm["Directions"]),
        CEM.create_extradatas(tm, tmtype, modeltype, T, 𝒫),
    )

    return tmp
end

function create_single_transmission_mode(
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
        time_profile(tm["Consumption_rate"], T),
        time_profile(tm["Trans_cap"], T),
        time_profile(tm["Trans_loss"], T),
        time_profile(tm["Opex_var"], T),
        time_profile(tm["Opex_fixed"], T),
        tm["Linepack_energy_share"],
        init_dir(tm["Directions"]),
        CEM.create_extradatas(tm, tmtype, modeltype, T, 𝒫),
    )

    return tmp
end
