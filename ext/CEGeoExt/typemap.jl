""" 
TMTypes is a mapping of the transmission mode type names to the transmission mode julia types necessary to create the correct instances when reading input data.
"""
TMTypes = Dict(
    "RefStatic" => EMG.RefStatic,
    "RefDynamic" => EMG.RefDynamic,
    "PipeMode"=> EMG.PipeSimple,
)
""" 
AreaTypes is a mapping of the areas type names to the areas julia types necessary to create the correct instances when reading input data.
"""
AreaTypes = Dict(
    "RefArea" => EMG.RefArea,
    "LimitedExchangeArea" => EMG.LimitedExchangeArea,
)