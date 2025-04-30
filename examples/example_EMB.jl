using Pkg
# Activate the local environment including EnergyModelsBase, HiGHS, PrettyTables
Pkg.activate(@__DIR__)
# Install the dependencies.
Pkg.instantiate()

# Import the required packages
using HiGHS
using JuMP
using EnergyModelsBase
using EnergyModelsInputs
using TimeStruct

# The use of storyline is optional. If using a storyline, it is defined as in the line below:
#storyline = INP.RefStoryline("Default")

# Defining the case and optimizer parameters:
datafolder = joinpath(pkgdir(EnergyModelsInputs), "test", "data")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
casetype = EnergyModelsInputs.BaseCase()
type_of_model = OperationalModel
casename = "case_base"
optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

# Building the case and model
m, case, modeltype = setup_case_model(datafolder, type_of_model, casename, T, casetype)

# If using a storyline, the previous line becomes:
# m, case, modeltype = INP.setup_case_model(datafolder, type_of_model, casename, T, storyline, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)
