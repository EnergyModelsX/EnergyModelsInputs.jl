"""
    INP.add_additional_fields!(map::OrderedDict{String,Any}, node::Union{CCSRetroFit, NetworkNodeWithRetrofit})

Add additional fields to the map for a `CCSRetroFit` or a `NetworkNodeWithRetrofit`
compared to a `RefNetworkNode`.
"""
function INP.add_additional_fields!(
    map::OrderedDict{String,Any},
    ::Union{CCSRetroFit,NetworkNodeWithRetrofit},
)
    map["co2_proxy_resource"] = EMCO2.co2_proxy
end
