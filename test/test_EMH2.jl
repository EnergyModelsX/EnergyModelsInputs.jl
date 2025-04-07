# Create a simplified function for creating the case
function test_case_hydrogen(name, 𝒯)
    return setup_case_model(
        joinpath(pkgdir(EnergyModelsInputs), "test", "TestData", "EMH2"),
        OperationalModel,
        name,
        𝒯,
        BaseCase()
    )
end

@testset "SimpleElectrolyzer and Electrolyzer" begin
    # Create a sample test case for the system
    # The example is based on the example in the test folder.
    function test_electrolysis(name, type)
        # Run and solve the model
        𝒯 = TwoLevel(4, 4, SimpleTimes(5, 2); op_per_strat=8760)
        m, case = test_case_hydrogen(name, 𝒯)
        set_optimizer(m, optimizer_scip)
        optimize!(m)

        # Test for solving the model
        @test termination_status(m) == MOI.OPTIMAL

        # Extract the required resource
        𝒫 = case[:products]
        𝒩 = case[:nodes]
        power = filter(x -> x.id == "power", 𝒫)[1]
        h2 = filter(x -> x.id == "H2", 𝒫)[1]

        # Extract the node and check its type
        elec = filter(x -> x.id == "electrolyzer", 𝒩)[1]
        @test isa(elec, type)

        # Check data transformation and values in node
        @test capacity(elec) == FixedProfile(100)
        @test opex_var(elec) == FixedProfile(5)
        @test opex_fixed(elec) == FixedProfile(0)
        @test inputs(elec) == Resource[power]
        @test inputs(elec, power) == 1
        @test outputs(elec) == Resource[h2]
        @test outputs(elec, h2) == 0.69
        @test EMH2.degradation_rate(elec) == 0.1
        @test EMH2.stack_replacement_cost(elec) == FixedProfile(1.5e5)
        @test EMH2.stack_lifetime(elec) == 65000
        @test EMH2.max_load(elec) == FixedProfile(1.0)
        @test EMH2.min_load(elec) == FixedProfile(0.0)
    end

    # Test of the SimpleElectrolyzer
    casename = "case_electrolysis_simple"
    test_electrolysis(casename, SimpleElectrolyzer)

    # Test of the Electrolyzer
    casename = "case_electrolysis"
    test_electrolysis(casename, Electrolyzer)
end
