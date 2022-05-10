push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport")
push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport\\Packages")

using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK
CEM=CleanExportMain

datafolder="C:\\Users\\dimitrip\\CleanExport\\Data"

modeltype=EnergyModelsBase.OperationalModel()
CEM.create_case(modeltype,datafolder,CEM.casedata)

#CEM.run_model(modeltype,GLPK.Optimizer,datafolder)