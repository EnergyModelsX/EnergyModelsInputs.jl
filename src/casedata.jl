scenario=Scenario("Base",
         ["Source1","Test1","Test4","Sink1"])

scenario1=Scenario1("Base",
         ["Source1","Test1","Test4","Sink1"])

Scenario2("Test2",
         ["Source1","Test2","Test4","Sink1"])

Scenario3("Test3",
         ["Source1","Test3","Test4","Sink1"])


#=          Scenario1(Base,
         ["Area1","Area2"], 
         Dict("Area1"=>["Source1","Test1","Test4","Sink1"],"Area2"=>["Source1","Test1","Test4"]))

Scenario2(Base,
         ["Area1","Area2"], 
         Dict("Area1"=>["Source1","Test2","Test4","Sink1"],"Area2"=>["Source1","Test2","Test4"]))

Scenario3(Base,
         ["Area1","Area2"], 
         Dict("Area1"=>["Source1","Test2","Test4","Sink1"],"Area2"=>["Source1","Test3","Test4"]))
 =#
types=Dict("RefSource" => EnergyModelsBase.RefSource,
 "RefGeneration" => EnergyModelsBase.RefGeneration,
 "RefStorage" => EnergyModelsBase.RefStorage,
 "RefSink" => EnergyModelsBase.RefSink,
 )

 T = UniformTwoLevel(1, 4, 1, UniformTimes(1, 24, 1))
                                  
#casedata= CaseData(scenario,types,T)