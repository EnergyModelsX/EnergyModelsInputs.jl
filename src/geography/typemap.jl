""" 
TMTypes is a mapping of the transmission mode type names to the transmission mode julia types necessary to create the correct instances when reading input data.
"""
TMTypes = Dict(
    "RefStatic" => EnergyModelsGeography.RefStatic,
    "RefDynamic" => EnergyModelsGeography.RefDynamic,
    "PipeMode"=> EnergyModelsGeography.PipeSimple,
)

AreaTypes = Dict(
    "RefArea" => EnergyModelsGeography.RefArea,
    "LimitedExchangeArea" => EnergyModelsGeography.LimitedExchangeArea,
)