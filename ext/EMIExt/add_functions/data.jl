"""
    create_single_extradata(extra_data, casedata, node, nodetype, modeltype::InvestmentModels.InvestmentModel, datatype::Type{InvData}, casetype)

The function is used to add the extra data of a node when using the InvestmentModels package.
"""
function INP.create_single_extradata(
    extra_data,
    casedata,
    nodedata_inv,
    nodetype,
    modeltype::InvestmentModel,
    datatype::Type{InvestmentData},
    casetype,
)
    T = INP.time_structure(casedata)

    invdata_input, start_cap = get_invdata_input(nodedata_inv, T, nodetype)

    push!(
        extra_data,
        SingleInvData(invdata_input...),
    )

    return extra_data
end

"""
    create_single_extradata(extra_data, casedata, node, nodetype::Type{RefStorage}, modeltype::InvestmentModels.InvestmentModel, datatype::Type{InvDataStorage}, casetype)

The function is used to create the extra data of a storage node when using the EnergyModelsInvestments package.
"""
function INP.create_single_extradata(
    extra_data,
    casedata,
    nodedata_inv,
    nodetype,
    modeltype::InvestmentModel,
    datatype::Type{StorageInvData},
    casetype,
)
    T = INP.time_structure(casedata)

    storinvdata_input = Dict()
    for input_type ∈ ["charge", "discharge", "level"]
        if any(key -> occursin(input_type, key), keys(nodedata_inv))
            invdata_input, start_cap =
                get_invdata_input(nodedata_inv, T, nodetype; str = input_type)

            if start_cap == true
                storinvdata_input[Symbol(input_type)] = StartInvData(invdata_input...)
            else
                storinvdata_input[Symbol(input_type)] = NoStartInvData(invdata_input...)
            end
        end
    end

    push!(
        extra_data,
        StorageInvData(; storinvdata_input...))

    return extra_data
end

"""
    get_invdata_input(nodedata_inv, T, nodetype; str=nothing)

The function is used to retrieve the input investment data that isneeded to create the InvestmentData instance.
inputs:
    -nodedata_inv: investment data for the given node
    -T: timestructure
    -str: keyword argument used to define the additional string in the fieldname of the input
    -nodetype: the type of the node, used for multiple dispatch
outputs:
    -invdata_input:
    -start_cap:
"""
function get_invdata_input(nodedata_inv, T, nodetype; str = nothing)
    invest_lifetime_mode = get_lifetime_mode(nodedata_inv, nodetype; str)

    inv_mode = get_inv_mode(nodedata_inv, nodetype; str)
    inv_mode_fields = INVMODEFIELDS_MAP[INVTYPE_MAP[inv_mode]]

    inv_mode_opt = []
    for field ∈ inv_mode_fields
        value = get_field(nodedata_inv, field, nothing, nodetype; str)
        if !isnothing(value)
            push!(inv_mode_opt, time_profile(value, T))
        else
            println(
                "Warning: Missing field $(field) in one of your node with investment type $(string(INVTYPE_MAP[inv_mode]))",
            )
        end
    end

    b_start_cap = false
    invdata_input = []
    push!(invdata_input, time_profile(get_CAPEX(nodedata_inv, nodetype; str), T)) # capex
    push!(invdata_input, time_profile(get_max_inst(nodedata_inv, nodetype; str), T)) # max_inst

    start_cap = get_start_cap(nodedata_inv, nodetype; str)
    if !isnothing(start_cap) && start_cap != 0
        b_start_cap = true
        push!(invdata_input, time_profile(init_capstart(start_cap), T)) # initial
    end
    push!(invdata_input, INVTYPE_MAP[inv_mode](inv_mode_opt...)) # investment mode
    if LIFEMODE_MAP[invest_lifetime_mode] != UnlimitedLife
        lifetime = time_profile(get_lifetime(nodedata_inv, nodetype; str), T)
        push!(invdata_input, LIFEMODE_MAP[invest_lifetime_mode](lifetime)) #lifemode
    end

    return invdata_input, start_cap
end

"""
    get_field(nodedata_inv, field::String, default, nodetype; str=nothing)

Retrieve a field value from `nodedata_inv`, optionally replacing "capacity" in the field name with `str`.
"""
function get_field(nodedata_inv, field::String, default, nodetype; str = nothing)
    return get(
        nodedata_inv,
        (isnothing(str) ? field : replace(field, "capacity" => str)),
        default,
    )
end

"""
    get_lifetime_mode(nodedata_inv, nodetype; str)

Get the lifetime mode for a node, defaulting to "Unlimited".
"""
function get_lifetime_mode(nodedata_inv, nodetype; str)
    return get_field(
        nodedata_inv,
        "invest_capacity_lifetime_mode",
        "Unlimited",
        nodetype;
        str,
    )
end

"""
    get_inv_mode(nodedata_inv, nodetype; str)

Get investment mode of a node, defaulting to "Continuous".
"""
function get_inv_mode(nodedata_inv, nodetype; str)
    return get_field(
        nodedata_inv,
        "invest_capacity_investment_mode",
        "Continuous",
        nodetype;
        str,
    )
end

"""
    get_CAPEX(nodedata_inv, nodetype; str)

Get the CAPEX of a node.
"""
function get_CAPEX(nodedata_inv, nodetype; str)
    return get_field(nodedata_inv, "invest_capacity_CAPEX", nothing, nodetype; str)
end

"""
    get_max_inst(nodedata_inv, nodetype; str)

Get the maximum installed investment capacity of a node.
"""
function get_max_inst(nodedata_inv, nodetype; str)
    return get_field(nodedata_inv, "invest_capacity_max_installed", nothing, nodetype; str)
end

"""
    get_start_cap(nodedata_inv, nodetype; str)

Get the starting investment capacity of a node.
"""
function get_start_cap(nodedata_inv, nodetype; str)
    return get_field(nodedata_inv, "invest_capacity_initial", nothing, nodetype; str)
end

"""
    get_lifetime(nodedata_inv, nodetype; str)

Get the lifetime of a node.
"""
function get_lifetime(nodedata_inv, nodetype; str)
    return get_field(nodedata_inv, "invest_capacity_lifetime", nothing, nodetype; str)
end
