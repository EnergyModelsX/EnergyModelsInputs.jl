""" 
TMTypes is a mapping of the transmission mode type names to the transmission mode julia types necessary to create the correct instances when reading input data.
"""
TMTypes = Dict(
    "RefStatic" => Geography.RefStatic,
    "RefDynamic" => Geography.RefDynamic,
    "PipelineMode"=> Geography.PipelineMode,
)