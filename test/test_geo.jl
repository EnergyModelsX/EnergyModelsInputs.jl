push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport")
push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport\\Packages")

using Geography
using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK

const GEO=Geography
const CEM=CleanExportMain


datafolder="C:\\Users\\dimitrip\\CleanExport\\TestData"

#casedata= CaseData(scenario,types,T)
casedata= CEM.CaseData(CEM.case,CEM.Storyline("Storyline_Test"),CEM.read_CaseDesc(datafolder,"GeoCaseDesc"),CEM.T,Dict(""=> CEM.EmptyExtraCaseData()))

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=EnergyModelsBase.OperationalModel()

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)