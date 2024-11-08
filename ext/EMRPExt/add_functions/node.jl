function INP.create_single_node(
    nodetype::Type{NonDisRES},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = NonDisRES(
        i,
        time_profile(node["capacity"], INP.time_structure(casedata)),
        time_profile(node["profile"], INP.time_structure(casedata)),
        time_profile(node["OPEX_variable"], INP.time_structure(casedata)),
        time_profile(node["OPEX_fixed"], INP.time_structure(casedata)),
        resource_dict(Dict(node["output"]), INP.products(casedata)),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function INP.create_single_node(
    nodetype::Type{HydroStor},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = HydroStor{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        INP.get_level_parameters(
            INP.STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        INP.get_discharge_parameters(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["level_initial"], INP.time_structure(casedata)),
        time_profile(node["level_inflow"], INP.time_structure(casedata)),
        time_profile(node["level_min"], INP.time_structure(casedata)),
        resource_match(node["stored_resource"], INP.products(casedata)),
        resource_dict(Dict(node["input"]), INP.products(casedata)),
        resource_dict(Dict(node["output"]), INP.products(casedata)),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end

function INP.create_single_node(
    nodetype::Type{PumpedHydroStor},
    casedata,
    node,
    i,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
    casetype,
)
    tmp = PumpedHydroStor{INP.STORAGEBEHAVIOR_MAP[node["storage_behavior"]]}(
        i,
        INP.get_charge_parameters(
            INP.STORAGEPARAMETERS_MAP[node["charge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        INP.get_level_parameters(
            INP.STORAGEPARAMETERS_MAP[node["level_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        INP.get_discharge_parameters(
            INP.STORAGEPARAMETERS_MAP[node["discharge_parameters_type"]],
            casedata,
            node,
            storyline,
            modeltype,
            casetype,
        ),
        time_profile(node["level_initial"], INP.time_structure(casedata)),
        time_profile(node["level_inflow"], INP.time_structure(casedata)),
        time_profile(node["level_min"], INP.time_structure(casedata)),
        resource_match(node["stored_resource"], INP.products(casedata)),
        resource_dict(Dict(node["input"]), INP.products(casedata)),
        resource_dict(Dict(node["output"]), INP.products(casedata)),
        INP.create_extradatas(node, nodetype, modeltype, casedata),
    )

    return tmp
end
