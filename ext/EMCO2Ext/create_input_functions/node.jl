"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, node::Union{CCSRetroFit, NetworkNodeWithRetrofit})

Add additional fields to the map for a `CCSRetroFit` or a `NetworkNodeWithRetrofit`
compared to a `RefNetworkNode`.
"""
function EMInp.add_additional_fields!(
    map::OrderedDict{String,Any},
    ::Union{CCSRetroFit,NetworkNodeWithRetrofit},
)
    map["resource_co2_proxy"] = EMCO2.co2_proxy
end
