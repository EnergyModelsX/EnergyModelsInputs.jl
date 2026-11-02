subfolder = joinpath(datafolder, "EMB_folder_structure")

# Create a sample test case for the system corresponding to the original system
𝒯 = TwoLevel(4, 1, SimpleTimes(4, 2))
𝒯ᴵⁿᵛ = strategic_periods(𝒯)

# Test that the handling throws an error exception, if the name is wrong
@test_throws ErrorException setup_case_model(
    subfolder,
    OperationalModel,
    𝒯,
    BaseCase("case_base"),
)

############################################################################################
# Create the reference case
m_full, _, _, merge_folder =
    setup_case_model(
        subfolder,
        OperationalModel,
        𝒯,
        BaseCase("case");
        keep_tmp_files=true,
    )

# Run and solve the model
set_optimizer(m_full, optimizer)
optimize!(m_full)

# Test for solving the model
@test termination_status(m_full) == MOI.OPTIMAL
@test objective_value(m_full) ≈ -4356.8755

# Remove the tmp folder
rm(merge_folder; recursive=true)

############################################################################################
# Test the case-tech split to be equal
m_case_tech, _, _ =
    setup_case_model(subfolder, OperationalModel, 𝒯, BaseCase("case_split_node"))

# Run and solve the model
set_optimizer(m_case_tech, optimizer)
optimize!(m_case_tech)

# Test for solving the model
@test termination_status(m_case_tech) == MOI.OPTIMAL

# Test equality
@test objective_value(m_full) ≈ objective_value(m_case_tech)

############################################################################################
# Test the case-link split to be equal
m_case_link, _, _ =
    setup_case_model(subfolder, OperationalModel, 𝒯, BaseCase("case_split_link"))

# Run and solve the model
set_optimizer(m_case_link, optimizer)
optimize!(m_case_link)

# Test for solving the model
@test termination_status(m_case_link) == MOI.OPTIMAL

# Test equality
@test objective_value(m_full) ≈ objective_value(m_case_link)

############################################################################################
# Test the techs split case to be equal
inp_case = BaseCase("global_data", "resources", "techs_split", "case_split")
m_techs, _, _ = setup_case_model(subfolder, OperationalModel, 𝒯, inp_case)

# Run and solve the model
set_optimizer(m_techs, optimizer)
optimize!(m_techs)

# Test for solving the model
@test termination_status(m_techs) == MOI.OPTIMAL

# Test equality
@test objective_value(m_full) ≈ objective_value(m_techs)

############################################################################################
# Create the reference storyline
𝒯 = TwoLevel(4, 1, SimpleTimes(4, 2); op_per_strat=8760)
storyline = Storyline("storyline")

# Building the case and model
m_full, _, _ =
    setup_case_model(subfolder, InvestmentModel, 𝒯, storyline, BaseCase("case"))

# Run and solve the model
set_optimizer(m_full, optimizer)
optimize!(m_full)

# Test for solving the model
@test termination_status(m_full) == MOI.OPTIMAL

############################################################################################
# Test the case-tech split case to be equal
m_case_tech, _, _ =
    setup_case_model(subfolder, InvestmentModel, 𝒯, storyline, BaseCase("case_split_node"))

# Run and solve the model
set_optimizer(m_case_tech, optimizer)
optimize!(m_case_tech)

# Test for solving the model
@test termination_status(m_case_tech) == MOI.OPTIMAL

# Test equality
@test objective_value(m_full) ≈ objective_value(m_case_tech)

############################################################################################
# Test the techs split case to be equal
inp_case = BaseCase("global_data", "resources", "techs_split", "case_split")

# The file `settings.yml` only exists in the storyline folder and is hence ignored
msg =
    "The file `settings.yml` in the folder `techs_split` of the storyline `storyline` " *
    "does not exist in the folder `techs_split` of `Default`. It is hence ignored."
m_techs, case, _ = @test_logs (:warn, msg) setup_case_model(
    subfolder,
    InvestmentModel,
    𝒯,
    storyline,
    inp_case,
)

# Run and solve the model
set_optimizer(m_techs, optimizer)
optimize!(m_techs)

# Test for solving the model
@test termination_status(m_techs) == MOI.OPTIMAL

# Test equality
@test objective_value(m_full) ≈ objective_value(m_techs)

############################################################################################
# Test the wrong input provides errors
storyline = Storyline("storyline_fail")
@test_throws ErrorException setup_case_model(
    subfolder, InvestmentModel, 𝒯, storyline, BaseCase("case_split_node"),
)
@test_throws ErrorException setup_case_model(
    subfolder, InvestmentModel, 𝒯, storyline, BaseCase("case"),
)
