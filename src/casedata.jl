
storyline=Storyline("Base")

types=Dict("RefSource" => EnergyModelsBase.RefSource,
 "RefGeneration" => EnergyModelsBase.RefGeneration,
 "RefStorage" => EnergyModelsBase.RefStorage,
 "RefSink" => EnergyModelsBase.RefSink,
 )

 T = UniformTwoLevel(1, 4, 1, UniformTimes(1, 24, 1))

 case= BaseCase()

 extracasedata=Dict(""=>EmptyExtraCaseData())
                                  