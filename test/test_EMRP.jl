@testset "NonDisRes and HydroStorage" begin
    # Create a sample test case for the system
    𝒯 = TwoLevel(4, 1, SimpleTimes(24, 2))
    casetype = BaseCase("case_hydro_simple")
    type_of_model = OperationalModel
    casename = "case_hydro_simple"
    m, case, modeltype = setup_case_model(
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMRP"),
        type_of_model,
        𝒯,
        casetype,
    )

    # Run and solve the model
    set_optimizer(m, optimizer)
    optimize!(m)

    # Test for solving the model
    @test termination_status(m) == MOI.OPTIMAL

    # Extract the required resource
    𝒫 = get_products(case)
    𝒩 = get_nodes(case)
    power = filter(x -> x.id == "Power", 𝒫)[1]
    init_prof = StrategicProfile([20, 25, 30, 20])
    min_prof = StrategicProfile([0.1, 0.2, 0.05, 0.1])

    @testset "NonDisRES" begin
        # Extract the node and check its type
        wind_power = filter(x -> x.id == "wind_power", 𝒩)[1]
        @test isa(wind_power, NonDisRES)

        # Check data transformation and values in node
        @test capacity(wind_power) == FixedProfile(Int64(2))
        @test opex_var(wind_power) == FixedProfile(10)
        @test opex_fixed(wind_power) == FixedProfile(10)
        @test outputs(wind_power) == Resource[power]
        @test outputs(wind_power, power) == 1
    end

    @testset "HydroStor" begin
        # Extract the node and check its type
        hydro = filter(x -> x.id == "hydro_simple", 𝒩)[1]
        @test isa(hydro, HydroStor{CyclicStrategic})

        # Check the proper inclusion of the storage parameters
        @test isa(level(hydro), StorCapOpexFixed)
        @test isa(discharge(hydro), StorCapOpexVar)

        # Check data transformation and values in node
        @test capacity(discharge(hydro)) == FixedProfile(2)
        @test capacity(level(hydro)) == FixedProfile(40)
        @test opex_var(discharge(hydro)) == FixedProfile(10)
        @test opex_fixed(level(hydro)) == FixedProfile(11)
        @test all(EMRP.level_init(hydro, t) ≈ init_prof[t] for t ∈ 𝒯)
        @test EMRP.level_inflow(hydro) == FixedProfile(12)
        @test all(EMRP.level_min(hydro, t) ≈ min_prof[t] for t ∈ 𝒯)
        @test storage_resource(hydro) == power
        @test inputs(hydro) == Resource[power]
        @test inputs(hydro, power) == 0.9
        @test outputs(hydro) == Resource[power]
        @test outputs(hydro, power) == 1
    end

    @testset "PumpedHydroStor" begin
        # Extract the node and check its type
        pumped_hydro = filter(x -> x.id == "pumped_hydro", 𝒩)[1]
        @test isa(pumped_hydro, PumpedHydroStor{CyclicStrategic})

        # Check the proper inclusion of the storage parameters
        @test isa(charge(pumped_hydro), StorCapOpexVar)
        @test isa(level(pumped_hydro), StorCapOpexFixed)
        @test isa(discharge(pumped_hydro), StorCapOpexVar)

        # Check data transformation and values in node
        @test capacity(discharge(pumped_hydro)) == FixedProfile(3)
        @test capacity(charge(pumped_hydro)) == FixedProfile(3)
        @test capacity(level(pumped_hydro)) == FixedProfile(45)
        @test opex_var(charge(pumped_hydro)) == FixedProfile(6)
        @test opex_var(discharge(pumped_hydro)) == FixedProfile(7)
        @test opex_fixed(level(pumped_hydro)) == FixedProfile(10)
        @test all(EMRP.level_init(pumped_hydro, t) ≈ init_prof[t] * 0.7 for t ∈ 𝒯)
        @test EMRP.level_inflow(pumped_hydro) == FixedProfile(8)
        @test all(EMRP.level_min(pumped_hydro, t) ≈ min_prof[t] * 0.7 for t ∈ 𝒯)
        @test storage_resource(pumped_hydro) == power
        @test inputs(pumped_hydro) == Resource[power]
        @test inputs(pumped_hydro, power) == 0.9
        @test outputs(pumped_hydro) == Resource[power]
        @test outputs(pumped_hydro, power) == 1
    end

    default_to_tech::OrderedDict{String,Dict} = OrderedDict(
        "default_direct" => Dict(
            :ids => [l.id for l ∈ get_links(case) if isa(l, Direct)],
            :anchor => "default_direct",
            :id => "direct_link",
        ),
        "default_ElDemand" => Dict(
            :ids => ["el_demand"],
            :anchor => "default_ElDemand",
            :id => "ElDemand",
        ))
    test_create_input_files(
        case,
        modeltype,
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMRP"),
        "case_hydro_simple",
        BaseCase,
        m,
        𝒯;
        default_to_tech,
    )
end

# The example is based on the example within the package
@testset "Detailed hydropower" begin
    # Variables for the individual entries of the time structure
    op_duration = [1, 1, 2, 3] .* 24 # Operational period duration
    op_number = length(op_duration)   # Number of operational periods
    operational_periods = SimpleTimes(op_number, op_duration)

    # Create the time structure and global data
    𝒯 = TwoLevel(4, 1, operational_periods; op_per_strat=168)
    casetype = BaseCase("case_hydro_detailed")
    type_of_model = OperationalModel
    m, case, modeltype = setup_case_model(
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMRP"),
        type_of_model,
        𝒯,
        casetype,
    )

    set_optimizer(m, optimizer)
    optimize!(m)

    # Test for solving the model
    @test termination_status(m) == MOI.OPTIMAL

    # Extract the required resource
    𝒫 = get_products(case)
    𝒩 = get_nodes(case)
    power = filter(x -> x.id == "Power", 𝒫)[1]
    water = filter(x -> x.id == "Water", 𝒫)[1]

    @testset "HydroReservoir" begin
        # Extract the node and check its type
        res_up = filter(x -> x.id == "reservoir_up", 𝒩)[1]
        @test isa(res_up, HydroReservoir{CyclicStrategic})
        @test isa(level(res_up), StorCap)

        # Check data transformation and values in the node
        @test capacity(level(res_up)) == FixedProfile(10)
        @test EMRP.vol_inflow(res_up) == FixedProfile(0.036)
        @test storage_resource(res_up) == water

        # Extract the schedule constraint and check the provided data
        schedule_data = EMRP.constraint_data(res_up)[1]
        @test isa(schedule_data, ScheduleConstraint{MinSchedule})
        @test EMRP.resource(schedule_data) == water
        @test all(EMRP.value(schedule_data, t) ≈ 0 for t ∈ 𝒯)
        @test all(EMRP.penalty(schedule_data, t) ≈ 100 for t ∈ 𝒯)
        @test all(EMRP.has_penalty(schedule_data, t) for t ∈ 𝒯)
    end

    @testset "HydroGenerator" begin
        # Extract the node and check its type
        gen_up = filter(x -> x.id == "hydro_gen_up", 𝒩)[1]
        @test isa(gen_up, HydroGenerator)
        @test isa(EMRP.pq_curve(gen_up), PqPoints)

        # Check data transformation and values in the node
        @test capacity(gen_up) == FixedProfile(20)
        @test opex_var(gen_up) == FixedProfile(0)
        @test opex_fixed(gen_up) == FixedProfile(0)
        @test EMRP.electricity_resource(gen_up) == power
        @test EMRP.water_resource(gen_up) == water
        @test all(EMRP.power_level(EMRP.pq_curve(gen_up)) == [0.0, 0.5, 1.0])
        @test all(EMRP.discharge_level(EMRP.pq_curve(gen_up)) == [0.0, 0.0018, 0.00396])

        # Extract the schedule constraint and check the provided data
        schedule_data = EMRP.constraint_data(gen_up)[1]
        @test isa(schedule_data, ScheduleConstraint{MaxSchedule})
        @test EMRP.resource(schedule_data) == power
        @test all(EMRP.value(schedule_data, t) ≈ 1 for t ∈ 𝒯)
        @test all(EMRP.penalty(schedule_data, t) ≈ 100 for t ∈ 𝒯)
        @test all(EMRP.has_penalty(schedule_data, t) for t ∈ 𝒯)
    end

    @testset "HydroPump" begin
        # Extract the node and check its type
        pump = filter(x -> x.id == "hydro_pump", 𝒩)[1]
        @test isa(pump, HydroPump)
        @test isa(EMRP.pq_curve(pump), PqPoints)

        # Check data transformation and values in the node
        @test capacity(pump) == FixedProfile(30)
        @test opex_var(pump) == FixedProfile(0)
        @test opex_fixed(pump) == FixedProfile(0)
        @test EMRP.electricity_resource(pump) == power
        @test EMRP.water_resource(pump) == water
        @test all(EMRP.power_level(EMRP.pq_curve(pump)) == [0.0, 0.5, 1.0])
        @test all(EMRP.discharge_level(EMRP.pq_curve(pump)) == [0.0, 0.0014, 0.0024])

        # Extract the schedule constraint and check the provided data
        schedule_data = EMRP.constraint_data(pump)[1]
        @test isa(schedule_data, ScheduleConstraint{EqualSchedule})
        @test EMRP.resource(schedule_data) == power
        @test all(EMRP.value(schedule_data, t) ≈ 1 for t ∈ 𝒯)
        @test all(EMRP.penalty(schedule_data, t) ≈ 100 for t ∈ 𝒯)
        @test all(!EMRP.has_penalty(schedule_data, t) for t ∈ 𝒯)
    end

    @testset "HydroGate" begin
        # Extract the node and check its type
        gate = filter(x -> x.id == "hydro_gate", 𝒩)[1]
        @test isa(gate, HydroGate)

        # Check data transformation and values in the node
        @test capacity(gate) == FixedProfile(0.072)
        @test opex_var(gate) == FixedProfile(0)
        @test opex_fixed(gate) == FixedProfile(0)
        @test gate.resource == water
    end

    default_to_tech::OrderedDict{String,Dict} = OrderedDict(
        "default_direct" => Dict(
            :ids => [l.id for l ∈ get_links(case) if isa(l, Direct)],
            :anchor => "default_direct",
            :id => "direct_link",
        ),
    )
    test_create_input_files(
        case,
        modeltype,
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMRP"),
        "case_hydro_detailed",
        BaseCase,
        m,
        𝒯;
        default_to_tech,
    )
end

@testset "Battery types" begin
    # Create a sample test case for the system
    𝒯 = TwoLevel(4, 1, SimpleTimes(24, 2); op_per_strat=8760)
    casetype = BaseCase("case_battery")
    type_of_model = OperationalModel
    m, case, modeltype = setup_case_model(
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMRP"),
        type_of_model,
        𝒯,
        casetype,
    )

    # Run and solve the model
    set_optimizer(m, optimizer)
    optimize!(m)

    # Extract the required resource
    𝒫 = get_products(case)
    𝒩 = get_nodes(case)
    power = filter(x -> x.id == "Power", 𝒫)[1]
    res_up = filter(x -> x.id == "reserve_up", 𝒫)[1]
    res_down = filter(x -> x.id == "reserve_down", 𝒫)[1]

    @testset "Battery" begin
        # Extract the node and check its type
        bat = filter(x -> x.id == "simple_battery_inf", 𝒩)[1]
        @test isa(bat, Battery{CyclicStrategic})
        @test isa(charge(bat), StorCap)
        @test isa(level(bat), StorCap)
        @test isa(discharge(bat), StorCap)
        @test isa(EMRP.battery_life(bat), InfLife)

        # Check data transformation and values in the node
        @test capacity(charge(bat)) == FixedProfile(50)
        @test capacity(level(bat)) == FixedProfile(100)
        @test capacity(discharge(bat)) == FixedProfile(50)
        @test storage_resource(bat) == power
        @test inputs(bat) == Resource[power]
        @test inputs(bat, power) == 0.9
        @test outputs(bat) == Resource[power]
        @test outputs(bat, power) == 0.95

        # Extract the node and check its type
        bat = filter(x -> x.id == "simple_battery_cycle", 𝒩)[1]
        @test isa(bat, Battery{CyclicStrategic})
        @test isa(charge(bat), StorCap)
        @test isa(level(bat), StorCap)
        @test isa(discharge(bat), StorCap)
        @test isa(EMRP.battery_life(bat), CycleLife)

        # Check data transformation and values in the node
        @test capacity(charge(bat)) == FixedProfile(50)
        @test capacity(level(bat)) == FixedProfile(100)
        @test capacity(discharge(bat)) == FixedProfile(50)
        @test storage_resource(bat) == power
        @test inputs(bat) == Resource[power]
        @test inputs(bat, power) == 0.9
        @test outputs(bat) == Resource[power]
        @test outputs(bat, power) == 0.95
        @test EMRP.cycles(bat) == 900
        @test EMRP.degradation(bat) == 0.2
        @test EMRP.stack_cost(bat) == FixedProfile(2e5)
    end

    @testset "ReserveBattery" begin
        # Extract the node and check its type
        res_bat = filter(x -> x.id == "reserve_battery_inf", 𝒩)[1]
        @test isa(res_bat, ReserveBattery{CyclicStrategic})
        @test isa(charge(res_bat), StorCap)
        @test isa(level(res_bat), StorCap)
        @test isa(discharge(res_bat), StorCap)
        @test isa(EMRP.battery_life(res_bat), InfLife)

        # Check data transformation and values in the node
        @test capacity(charge(res_bat)) == FixedProfile(50)
        @test capacity(level(res_bat)) == FixedProfile(100)
        @test capacity(discharge(res_bat)) == FixedProfile(50)
        @test storage_resource(res_bat) == power
        @test inputs(res_bat) == Resource[power]
        @test inputs(res_bat, power) == 0.9
        @test outputs(res_bat) == Resource[power, res_up, res_down]
        @test outputs(res_bat, power) == 0.95
        @test outputs(res_bat, res_up) == 0
        @test outputs(res_bat, res_down) == 0

        # Extract the node and check its type
        res_bat = filter(x -> x.id == "reserve_battery_cycle", 𝒩)[1]
        @test isa(res_bat, ReserveBattery{CyclicStrategic})
        @test isa(charge(res_bat), StorCap)
        @test isa(level(res_bat), StorCap)
        @test isa(discharge(res_bat), StorCap)
        @test isa(EMRP.battery_life(res_bat), CycleLife)

        # Check data transformation and values in the node
        @test capacity(charge(res_bat)) == FixedProfile(50)
        @test capacity(level(res_bat)) == FixedProfile(100)
        @test capacity(discharge(res_bat)) == FixedProfile(50)
        @test storage_resource(res_bat) == power
        @test inputs(res_bat) == Resource[power]
        @test inputs(res_bat, power) == 0.9
        @test outputs(res_bat) == Resource[power, res_up, res_down]
        @test outputs(res_bat, power) == 0.95
        @test outputs(res_bat, res_up) == 0
        @test outputs(res_bat, res_down) == 0
        @test EMRP.cycles(res_bat) == 900
        @test EMRP.degradation(res_bat) == 0.2
        @test EMRP.stack_cost(res_bat) == FixedProfile(2e5)
    end

    default_to_tech::OrderedDict{String,Dict} = OrderedDict(
        "default_direct" => Dict(
            :ids => [l.id for l ∈ get_links(case) if isa(l, Direct)],
            :anchor => "default_direct",
            :id => "direct_link",
        ),
    )
    test_create_input_files(
        case,
        modeltype,
        joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMRP"),
        "case_battery",
        BaseCase,
        m,
        𝒯;
        default_to_tech,
    )
end
