subfolder = joinpath(datafolder, "EMG_folder_structure")

# Create a sample test case for the system corresponding to the original system
𝒯 = TwoLevel(2, 1, SimpleTimes(4, 4))
𝒯ᴵⁿᵛ = strategic_periods(𝒯)

############################################################################################
# Create the reference case
m_full, _, _ = setup_case_model(subfolder, OperationalModel, 𝒯, GeoBaseCase("case"))

# Run and solve the model
set_optimizer(m_full, optimizer)
optimize!(m_full)

# Test for solving the model
@test termination_status(m_full) == MOI.OPTIMAL
@test objective_value(m_full) ≈ -2213.6961

############################################################################################
# Test the case-tech split to be equal
m_case, _, _ =
    setup_case_model(subfolder, OperationalModel, 𝒯, GeoBaseCase("case_split"))

# Run and solve the model
set_optimizer(m_case, optimizer)
optimize!(m_case)

# Test for solving the model
@test termination_status(m_case) == MOI.OPTIMAL

# Test equality
@test objective_value(m_full) ≈ objective_value(m_case)
