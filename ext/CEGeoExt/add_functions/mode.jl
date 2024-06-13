
"""
    create_single_transmission_mode(tmtype, casedata, tmname, tm, t, 𝒜, T::TimeStructure, 𝒜, 𝒫, storyline::AbstractStoryline, modeltype::EnergyModel, casetype)

The function create an instance of a single `TransmissionMode`.
"""
function create_single_transmission_mode(
    tmtype::Type{RefStatic},
    casedata,
    tmname,
    tm,
    t,
    𝒜,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    T = CEM.time_structure(casedata)
    𝒫 = CEM.products(casedata)

    d = get_distance_factor(tm, t, 𝒜)
    tm = update_CAPEX!(tm, d)

    tmp = RefStatic(
        tmname,
        product_tm(tm["resource"], 𝒫),
        time_profile(tm["capacity"], T),
        time_profile(d * tm["loss"], T),
        time_profile(tm["OPEX_variable"], T),
        time_profile(tm["OPEX_fixed"], T),
        tm["directions"],
        CEM.create_extradatas(tm, tmtype, modeltype, casedata),
    )

    return tmp
end

function create_single_transmission_mode(
    tmtype::Type{RefDynamic},
    casedata,
    tmname,
    tm,
    t,
    𝒜,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    T = CEM.time_structure(casedata)
    𝒫 = CEM.products(casedata)

    d = get_distance_factor(tm, t, 𝒜)

    update_CAPEX!(tm, d)

    tmp = RefDynamic(
        tmname,
        product_tm(tm["resource"], 𝒫),
        time_profile(tm["capacity"], T),
        time_profile(d * tm["loss"], T),
        time_profile(tm["OPEX_variable"], T),
        time_profile(tm["OPEX_fixed"], T),
        tm["directions"],
        CEM.create_extradatas(tm, tmtype, modeltype, casedata),
    )

    return tmp
end

function create_single_transmission_mode(
    tmtype::Type{PipeSimple},
    casedata,
    tmname,
    tm,
    t,
    𝒜,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    T = CEM.time_structure(casedata)
    𝒫 = CEM.products(casedata)

    d = get_distance_factor(tm, t, 𝒜)

    update_CAPEX!(tm, d)

    tmp = PipeSimple(
        tmname,
        product_tm(tm["inlet"], 𝒫),
        product_tm(tm["outlet"], 𝒫),
        product_tm(tm["consuming"], 𝒫),
        time_profile(tm["consumption_rate"], T),
        time_profile(tm["capacity"], T),
        time_profile(d * tm["loss"], T),
        time_profile(tm["OPEX_variable"], T),
        time_profile(tm["OPEX_fixed"], T),
        init_dir(tm["directions"]),
        CEM.create_extradatas(tm, tmtype, modeltype, casedata),
    )

    return tmp
end

function create_single_transmission_mode(
    tmtype::Type{PipeLinepackSimple},
    casedata,
    tmname,
    tm,
    t,
    𝒜,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    T = CEM.time_structure(casedata)
    𝒫 = CEM.products(casedata)

    d = get_distance_factor(tm, t, 𝒜)

    update_CAPEX!(tm, d)

    tmp = PipeLinepackSimple(
        tmname,
        product_tm(tm["inlet"], 𝒫),
        product_tm(tm["outlet"], 𝒫),
        product_tm(tm["consuming"], 𝒫),
        time_profile(tm["consumption_rate"], T),
        time_profile(tm["capacity"], T),
        time_profile(d * tm["loss"], T),
        time_profile(tm["OPEX_variable"], T),
        time_profile(tm["OPEX_fixed"], T),
        tm["energy_share"],
        init_dir(tm["directions"]),
        CEM.create_extradatas(tm, tmtype, modeltype, casedata),
    )

    return tmp
end
