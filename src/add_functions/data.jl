
"""
    add_extra_data(extra_data, node, nodetype, modeltype::EnergyModel, T)

The function is used to add the extra data of a node when using additional packages.
An example is ExtraInvData when using InvesmtneModels.jl. The function is redipatched
over for use with specific packages.
"""
function add_extra_data(extra_data, nodedata, nodetype, modeltype::EnergyModel, T, datatype)
    return extra_data
end
