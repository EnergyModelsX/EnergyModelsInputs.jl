using Pkg
# Activate the local environment including EnergyModelsBase, HiGHS, PrettyTables
Pkg.activate(@__DIR__)
# Install the dependencies.
Pkg.instantiate()

# Import the required packages
using HiGHS
using JuMP
using EnergyModelsBase
using CleanExport
using TimeStruct

# The use of storyline is optional. If using a storyline, it is defined as in the line below:
#storyline = CEM.RefStoryline("Default")

# Defining the case and optimizer parameters:
datafolder = joinpath(pkgdir(CleanExport), "test", "TestData")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
casetype = CleanExport.BaseCase()
type_of_model = OperationalModel
casename = "case_base"
optimizer = optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent() => true)

# Building the case and model
m, case = setup_case_model(datafolder, type_of_model, casename, T, casetype)

# If using a storyline, the previous line becomes:
# m, case = CEM.setup_case_model(datafolder, type_of_model, casename, T, storyline, casetype)

# Running the model
set_optimizer(m, optimizer)
optimize!(m)
