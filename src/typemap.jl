
""" 
Types is a mapping of the technology type names to the technology julia types necessary to create the correct instances whn reading input data.
"""
Types = Dict(
    "RefSource" => EnergyModelsBase.RefSource,
    "RefNetwork" => EnergyModelsBase.RefNetwork,
    "RefNetworkEmissions" => EnergyModelsBase.RefNetworkEmissions,
    "RefStorage" => EnergyModelsBase.RefStorage,
    "RefStorageEmissions" => EnergyModelsBase.RefStorageEmissions,
    "RefSink" => EnergyModelsBase.RefSink,

)

DataTypes = Dict{String,Data}()