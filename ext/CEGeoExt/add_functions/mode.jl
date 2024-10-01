
"""
    create_single_transmission_mode(
        tmtype::Type{<:TransmissionMode},
        casedata,
        tmname,
        tm,
        t_data,
        𝒜,
        storyline::CEM.AbstractStoryline,
        modeltype::EnergyModel,
        casetype,
    )

Returns a single transmission mode of the given `tmtype` with the data provided in tm.
The function can be redispatched for specific storylines or cases.

# Arguments
- `tmtype::Type{...}` is the corresponding transmission mode type. If you specify a new
  transmission mode, you have to change the dispatch to, _e.g._, `Type{PipeSimple}` for a
  `PipeSimple` transmission mode.
- `casedata` is the case data. It is necessary to include it to extract the used time structure.
- `tmname` is the name/id of the transmission mode.
- `tm` is the dictionary with the specific information of the transmission mode.
- `t_data` is the transmission data, a dictionary containing the 'from' and 'to' areas.
- `𝒜` is a collection of all area objects.
- `storyline` is the used storyline. It is not used in default, but can be used for changing
   all instances of a transmission mode type within a `Storyline`. In this case, it is
   necessary to create a new method.
- `modeltype::EnergyModel` is the `EnergyModelsX` modeltype.
- `casetype` is the case type. It is currently not used.

It is implemented for the default types of `EnergyModelsGeography`, that is:
- `RefStatic`,
- `RefDynamic`,
- `PipeSimple`, and
- `PipeLinepackSimple`.

If you have created a new tranmission mode description, it is nessary that you add a method
to this function.
"""
function create_single_transmission_mode(
    tmtype::Type{RefStatic},
    casedata,
    tmname,
    tm,
    t_data,
    𝒜,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    T = CEM.time_structure(casedata)
    𝒫 = CEM.products(casedata)

    d = get_distance_factor(tm, t_data, 𝒜)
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
    t_data,
    𝒜,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    T = CEM.time_structure(casedata)
    𝒫 = CEM.products(casedata)

    d = get_distance_factor(tm, t_data, 𝒜)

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
    t_data,
    𝒜,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    T = CEM.time_structure(casedata)
    𝒫 = CEM.products(casedata)

    d = get_distance_factor(tm, t_data, 𝒜)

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
    t_data,
    𝒜,
    storyline::CEM.AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    T = CEM.time_structure(casedata)
    𝒫 = CEM.products(casedata)

    d = get_distance_factor(tm, t_data, 𝒜)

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
