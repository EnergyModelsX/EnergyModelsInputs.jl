push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport")
push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport\\Packages")

using InvestmentModels
using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK

const IM=InvestmentModels
const CEM=CleanExportMain


datafolder="C:\\Users\\dimitrip\\CleanExport\\Data"

#casedata= CaseData(scenario,types,T)
casedata= CEM.InvCaseData(CEM.scenario,CEM.types,CEM.T,0.05)

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=InvestmentModels.InvestmentModel(casedata.r)

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)