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
casedata= CEM.CaseData(CEM.case,CEM.storyline,CEM.read_CaseDesc(datafolder,"CaseDesc"),CEM.types,CEM.T,Dict("InvestmentModel"=>CEM.InvCaseData(0.05)))

#modeltype=EnergyModelsBase.OperationalModel()
modeltype=InvestmentModels.InvestmentModel(casedata.ExtraCaseData["InvestmentModel"].r)

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m=CEM.run_model(modeltype,GLPK.Optimizer,datafolder,casedata)