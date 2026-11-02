# Create a simplified function for creating the case
function test_case_hydrogen(name, 𝒯)
    return setup_case_model(
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMH2"),
        OperationalModel,
        𝒯,
        BaseCase(name),
    )
end

@testset "SimpleElectrolyzer and Electrolyzer" begin
    # Create a sample test case for the system
    # The example is based on the example from the package
    function test_electrolysis(name, type)
        # Run and solve the model
        𝒯 = TwoLevel(4, 4, SimpleTimes(5, 2); op_per_strat=8760)
        m, case, modeltype = test_case_hydrogen(name, 𝒯)
        set_optimizer(m, optimizer_scip)
        optimize!(m)

        # Test for solving the model
        @test termination_status(m) == MOI.OPTIMAL

        # Extract the required resource
        𝒫 = get_products(case)
        𝒩 = get_nodes(case)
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

        test_create_input_files(
            case,
            modeltype,
            joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMH2"),
            name,
            BaseCase,
            m,
            𝒯;
            optimizer=optimizer_scip,
            create_default_elements_from_techs=false,
        )
    end

    # Test of the SimpleElectrolyzer
    casename = "case_electrolysis_simple"
    test_electrolysis(casename, SimpleElectrolyzer)

    # Test of the Electrolyzer
    casename = "case_electrolysis"
    test_electrolysis(casename, Electrolyzer)
end

@testset "SimpleHydrogenStorage and HydrogenStorage" begin
    # Create a sample test case for the system
    # The test case is based on the example from the package
    𝒯 = TwoLevel(4, 4, SimpleTimes(25, 2); op_per_strat=8760)

    # Test of the H2 storage cases
    m, case, modeltype = test_case_hydrogen("case_h2_stor", 𝒯)
    set_optimizer(m, optimizer_scip)
    optimize!(m)

    # Extract the required resource
    𝒫 = get_products(case)
    𝒩 = get_nodes(case)
    power = filter(x -> x.id == "power", 𝒫)[1]
    h2 = filter(x -> x.id == "H2", 𝒫)[1]

    function default_checks(stor)
        @test isa(charge(stor), StorCap)
        @test isa(level(stor), StorCap)
        @test capacity(charge(stor)) == FixedProfile(10)
        @test capacity(level(stor)) == FixedProfile(200)

        @test storage_resource(stor) == h2
        @test isempty(setdiff(inputs(stor), Resource[h2, power]))
        @test isempty(setdiff(Resource[h2, power], inputs(stor)))
        @test outputs(stor) == Resource[h2]
        @test EMH2.discharge_charge(stor) == 2.0
        @test EMH2.level_charge(stor) == 20.0
    end

    @testset "SimpleHydrogenStorage" begin
        # Extract the node and check its type
        h2_stor = filter(x -> x.id == "h2_storage_simple", 𝒩)[1]
        @test isa(h2_stor, SimpleHydrogenStorage{CyclicStrategic})

        # Check data transformation and values in the node
        default_checks(h2_stor)
        @test inputs(h2_stor, h2) == 1.0
        @test inputs(h2_stor, power) == 0.01
        @test outputs(h2_stor, h2) == 1.0
    end

    @testset "HydrogenStorage" begin
        # Extract the node and check its type
        h2_stor = filter(x -> x.id == "h2_storage_advanced", 𝒩)[1]
        @test isa(h2_stor, HydrogenStorage{CyclicStrategic})

        # Check data transformation and values in the node
        default_checks(h2_stor)
        @test EMH2.electricity_resource(h2_stor) == power
        @test EMH2.p_min(h2_stor) == 30
        @test EMH2.p_charge(h2_stor) == 45
        @test EMH2.p_max(h2_stor) == 100
    end

    test_create_input_files(
        case,
        modeltype,
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMH2"),
        "case_h2_stor",
        BaseCase,
        m,
        𝒯;
        optimizer=optimizer_scip,
        create_default_elements_from_techs=false,
    )
end

@testset "Reformer" begin
    # Create a sample test case for the system
    # The test case is based on the example from the package
    𝒯 = TwoLevel(4, 4, SimpleTimes(25, 2); op_per_strat=8760)

    # Test of the reformer case
    m, case, modeltype = test_case_hydrogen("case_reformer", 𝒯)
    set_optimizer(m, optimizer_scip)
    optimize!(m)

    # Extract the required resource
    𝒫 = get_products(case)
    𝒩 = get_nodes(case)
    ng = filter(x -> x.id == "ng", 𝒫)[1]
    co2 = filter(x -> x.id == "CO2", 𝒫)[1]
    power = filter(x -> x.id == "power", 𝒫)[1]
    h2 = filter(x -> x.id == "H2", 𝒫)[1]

    # Extract the node and check its type
    ref_bi_a = filter(x -> x.id == "reformer_bi_a", 𝒩)[1]

    # Check data transformation and values in the node
    @testset "General testset" begin
        @test capacity(ref_bi_a) == FixedProfile(50)
        @test opex_var(ref_bi_a) == FixedProfile(5)
        @test opex_fixed(ref_bi_a) == FixedProfile(0)
        @test isempty(setdiff(inputs(ref_bi_a), Resource[ng, power]))
        @test isempty(setdiff(Resource[ng, power], inputs(ref_bi_a)))
        @test inputs(ref_bi_a, ng) == 1.25
        @test inputs(ref_bi_a, power) == 0.11
        @test isempty(setdiff(outputs(ref_bi_a), Resource[h2, co2]))
        @test isempty(setdiff(Resource[h2, co2], outputs(ref_bi_a)))
        @test outputs(ref_bi_a, h2) == 1.0
        @test outputs(ref_bi_a, co2) == 0.0
        @test isa(node_data(ref_bi_a)[1], CaptureEnergyEmissions)
        @test co2_capture(node_data(ref_bi_a)[1]) == 0.92
        @test EMH2.min_load(ref_bi_a) == FixedProfile(0.2)
        @test EMH2.max_load(ref_bi_a) == FixedProfile(1.0)
        @test EMH2.opex_startup(ref_bi_a) == FixedProfile(0.2)
        @test EMH2.time_startup(ref_bi_a) == FixedProfile(5)
        @test EMH2.opex_shutdown(ref_bi_a) == FixedProfile(0.2)
        @test EMH2.time_shutdown(ref_bi_a) == FixedProfile(5)
        @test EMH2.opex_off(ref_bi_a) == FixedProfile(0.02)
        @test EMH2.time_off(ref_bi_a) == FixedProfile(10)
    end

    @testset "RampBi" begin
        # Check the ramping parameters
        @test isa(EMH2.ramp_limit(ref_bi_a), RampBi)
        @test EMH2.ramp_up(ref_bi_a) == FixedProfile(0.1)
        @test EMH2.ramp_down(ref_bi_a) == FixedProfile(0.1)

        # Extract the second node
        ref_bi_b = filter(x -> x.id == "reformer_bi_b", 𝒩)[1]
        @test isa(ref_bi_b, Reformer)

        # Check the ramping parameters
        @test isa(EMH2.ramp_limit(ref_bi_b), RampBi)
        @test EMH2.ramp_up(ref_bi_b) == FixedProfile(0.09)
        @test EMH2.ramp_down(ref_bi_b) == FixedProfile(0.11)
    end
    @testset "RampUp" begin
        # Extract the first node
        ref_up_a = filter(x -> x.id == "reformer_up_a", 𝒩)[1]
        @test isa(ref_up_a, Reformer)

        # Check the ramping parameters
        @test isa(EMH2.ramp_limit(ref_up_a), RampUp)
        @test EMH2.ramp_up(ref_up_a) == FixedProfile(0.1)

        # Extract the second node
        ref_up_b = filter(x -> x.id == "reformer_up_b", 𝒩)[1]
        @test isa(ref_up_b, Reformer)

        # Check the ramping parameters
        @test isa(EMH2.ramp_limit(ref_up_b), RampUp)
        @test EMH2.ramp_up(ref_up_b) == FixedProfile(0.09)
    end
    @testset "RampDown" begin
        # Extract and test the first node
        ref_down_a = filter(x -> x.id == "reformer_down_a", 𝒩)[1]
        @test isa(ref_down_a, Reformer)

        # Check the ramping parameters
        @test isa(EMH2.ramp_limit(ref_down_a), RampDown)
        @test EMH2.ramp_down(ref_down_a) == FixedProfile(0.1)

        # Extract the second node
        ref_down_b = filter(x -> x.id == "reformer_down_b", 𝒩)[1]
        @test isa(ref_down_b, Reformer)

        # Check the ramping parameters
        @test isa(EMH2.ramp_limit(ref_down_b), RampDown)
        @test EMH2.ramp_down(ref_down_b) == FixedProfile(0.11)
    end
    @testset "RampNone" begin
        # Extract and test the first node
        ref_none_a = filter(x -> x.id == "reformer_none_a", 𝒩)[1]
        @test isa(ref_none_a, Reformer)

        # Check the ramping parameters
        @test isa(EMH2.ramp_limit(ref_none_a), RampNone)

        # Extract the second node
        ref_none_b = filter(x -> x.id == "reformer_none_b", 𝒩)[1]
        @test isa(ref_none_b, Reformer)

        # Check the ramping parameters
        @test isa(EMH2.ramp_limit(ref_none_b), RampNone)
    end

    test_create_input_files(
        case,
        modeltype,
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMH2"),
        "case_reformer",
        BaseCase,
        m,
        𝒯;
        optimizer=optimizer_scip,
        create_default_elements_from_techs=false,
    )
end

@testset "Load limits and ramping parameters" begin
    EMH2Ext = Base.get_extension(EMInp, :EMH2Ext)
    𝒯 = TwoLevel(1, 1, SimpleTimes(2, 1))
    story = BaseStoryline()
    ramp_fun = EMH2Ext.get_ramp_parameters

    # Test that load limits of different number types are accepted
    load_data = Dict("minimum_load" => 0, "maximum_load" => 1.0)
    load_lim = EMH2Ext.get_load_limits(LoadLimits, load_data, "", 𝒯, story)
    @test isa(load_lim, LoadLimits{Float64})
    @test load_lim.min == 0.0
    @test load_lim.max == 1.0

    # Test that missing ramping limits result in an error
    msg =
        "The ramping type `RampBi` requires either the field `ramp_limit` or both " *
        "fields `ramp_limit_up` and `ramp_limit_down`."
    ramp_data = Dict("ramp_limit_up" => 0.1)
    @test_throws ArgumentError(msg) ramp_fun(RampBi, ramp_data, "", 𝒯, story)
    msg =
        "The ramping type `RampUp` requires either the field `ramp_limit` or the field " *
        "`ramp_limit_up`."
    ramp_data = Dict("ramp_limit_down" => 0.1)
    @test_throws ArgumentError(msg) ramp_fun(RampUp, ramp_data, "", 𝒯, story)
    msg =
        "The ramping type `RampDown` requires either the field `ramp_limit` or the " *
        "field `ramp_limit_down`."
    ramp_data = Dict("ramp_limit_up" => 0.1)
    @test_throws ArgumentError(msg) ramp_fun(RampDown, ramp_data, "", 𝒯, story)
end
