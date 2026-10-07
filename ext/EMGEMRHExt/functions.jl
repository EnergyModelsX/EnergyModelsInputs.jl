function EMInp.create_case(casedata::CaseData{EMGExt.FVGeoCaseDesc}, modeltype::EnergyModel)
    desc = case_desc(casedata)
    elements = EMInp.AbstractElementDesc[
        EMGExt.AreaTransDesc(get_areas(desc), get_transmissions(desc)),
        EMRHExt.FutureValueDesc(get_future_value(desc)),
    ]
    return EMInp.create_case(CaseData(casedata, EMInp.ElementCaseDesc(elements)), modeltype)
end
