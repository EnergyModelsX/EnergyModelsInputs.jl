
""" 
Types is a mapping of the technology type names to the technology julia types necessary to create the correct instances whn reading input data.
"""
Types = Dict(
    "RefSource" => EnergyModelsBase.RefSource,
    "RefNetworkNode" => EnergyModelsBase.RefNetworkNode,
    "RefStorage" => EnergyModelsBase.RefStorage,
    "RefStorageEmissions" => EnergyModelsBase.RefStorageEmissions,
    "RefSink" => EnergyModelsBase.RefSink,

)

"""
DataTypes initializes a mapping of the Data types that can be used to define package specific extra data.
"""
DataTypes = Dict{String,Type{<:Data}}()