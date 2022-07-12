
""" 
Types is a mapping of the technology type names to the technology julia types necessary to create the correct instances whn reading input data.
"""
Types = Dict(
    "RefSource" => EnergyModelsBase.RefSource,
    "RefGeneration" => EnergyModelsBase.RefGeneration,
    "RefStorage" => EnergyModelsBase.RefStorage,
    "RefSink" => EnergyModelsBase.RefSink,
)

