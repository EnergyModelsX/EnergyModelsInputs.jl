push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport")
push!(LOAD_PATH,"C:\\Users\\dimitrip\\CleanExport\\Packages")

using CleanExportMain
using EnergyModelsBase
using TimeStructures
using GLPK
using InvestmentModels
const CEM=CleanExportMain
const IM=InvestmentModels


datafolder="C:\\Users\\dimitrip\\CleanExport\\Data"

#casedata= CaseData(scenario,types,T)
casedata= IM.InvCaseData(CEM.scenario,CEM.types,CEM.T,0.05)

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=InvestmentModels.InvestmentModel(casedata.r)

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)