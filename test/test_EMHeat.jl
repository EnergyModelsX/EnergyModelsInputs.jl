# Create a sample test case for the system
# The example is based on the example from the package
# Run and solve the model
𝒯 = TwoLevel(4, 4, SimpleTimes(12, 2); op_per_strat=8760)
m, case, modeltype = setup_case_model(
    joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMHeat"),
    OperationalModel,
    𝒯,
    BaseCase("case_district_heat"),
)
set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

# Extract the required resource
𝒫 = get_products(case)
𝒩 = get_nodes(case)
ℒ = get_links(case)
heat_lt = filter(x -> x.id == "heat_lt", 𝒫)[1]
heat_ht = filter(x -> x.id == "heat_ht", 𝒫)[1]
power = filter(x -> x.id == "power", 𝒫)[1]

# Testset for the introduced resource
@testset "ResourceHeat" begin
    @test isa(heat_ht, ResourceHeat)
    @test EMHeat.t_supply(heat_ht) == FixedProfile(80)
    @test EMHeat.t_return(heat_ht) == FixedProfile(30)
end

# Testset for the introduced HeatPump node
@testset "HeatPump" begin
    # Extract the node and check its type
    hp = filter(x -> x.id == "heat_pump", 𝒩)[1]
    @test isa(hp, HeatPump)

    # Check data transformation and values in node
    @test capacity(hp) == FixedProfile(30)
    @test opex_var(hp) == FixedProfile(0)
    @test opex_fixed(hp) == FixedProfile(5)
    @test outputs(hp) == Resource[heat_ht]
    @test outputs(hp, heat_ht) == 1

    @test EMHeat.cap_lower_bound(hp) == 0.0
    @test all(EMHeat.t_source(hp, t) == 30 for t ∈ 𝒯)
    @test EMHeat.t_sink(hp) == FixedProfile(80)
    @test EMHeat.eff_carnot(hp) == FixedProfile(0.5)
    @test EMHeat.heat_in_resource(hp) == heat_lt
    @test EMHeat.driving_force_resource(hp) == power
end

# Testset for the introduced ThermalEnergyStorage node
@testset "ThermalEnergyStorage" begin
    # Extract the node and check its type
    ts = filter(x -> x.id == "tes_wo_dis", 𝒩)[1]
    @test isa(ts, ThermalEnergyStorage{CyclicStrategic})
    @test isa(charge(ts), StorCap)
    @test isa(level(ts), StorCap)

    # Check data transformation and values in node
    @test capacity(charge(ts)) == FixedProfile(10)
    @test capacity(level(ts)) == FixedProfile(200)
    @test storage_resource(ts) == heat_ht
    @test inputs(ts) == Resource[heat_ht]
    @test inputs(ts, heat_ht) == 1
    @test outputs(ts) == Resource[heat_ht]
    @test outputs(ts, heat_ht) == 1

    @test EMHeat.heat_loss_factor(ts) == 0.02

    # Extract the node and check its type
    ts = filter(x -> x.id == "tes_w_dis", 𝒩)[1]
    @test isa(ts, ThermalEnergyStorage{CyclicStrategic})
    @test isa(charge(ts), StorCap)
    @test isa(level(ts), StorCap)
    @test isa(discharge(ts), StorCap)

    # Check data transformation and values in node
    @test capacity(charge(ts)) == FixedProfile(10)
    @test capacity(level(ts)) == FixedProfile(200)
    @test capacity(discharge(ts)) == FixedProfile(20)
    @test storage_resource(ts) == heat_ht
    @test inputs(ts) == Resource[heat_ht]
    @test inputs(ts, heat_ht) == 1
    @test outputs(ts) == Resource[heat_ht]
    @test outputs(ts, heat_ht) == 1

    @test EMHeat.heat_loss_factor(ts) == 0.02
end

# Testset for the introduced BoundRateTES node
@testset "BoundRateTES" begin
    # Extract the node and check its type
    ts = filter(x -> x.id == "bound_rate_tes", 𝒩)[1]
    @test isa(ts, BoundRateTES{CyclicStrategic})
    @test isa(level(ts), StorCap)

    # Check data transformation and values in node
    @test capacity(level(ts)) == FixedProfile(200)
    @test storage_resource(ts) == heat_ht
    @test inputs(ts) == Resource[heat_ht]
    @test inputs(ts, heat_ht) == 1
    @test outputs(ts) == Resource[heat_ht]
    @test outputs(ts, heat_ht) == 1

    @test EMHeat.heat_loss_factor(ts) == 0.02
    @test EMHeat.level_charge(ts) == 1.0
    @test EMHeat.level_discharge(ts) == 0.5
end

# Testset for the introduced DHPipe link
@testset "DHPipe" begin
    # Extract the node and check its type
    dh_pipe = filter(x -> x.id == "lt_heat_source-heat_pump", ℒ)[1]
    @test isa(dh_pipe, DHPipe)

    # Check data transformation and values in node
    @test capacity(dh_pipe) == FixedProfile(50)

    @test EMHeat.resource_heat(dh_pipe) == heat_lt
    @test EMHeat.pipe_length(dh_pipe) == 2000000.0
    @test EMHeat.pipe_loss_factor(dh_pipe) == 2.5e-8
    @test EMHeat.t_ground(dh_pipe) == FixedProfile(10)
    @test isempty(link_data(dh_pipe))
end
default_to_tech::OrderedDict{String,Dict} = OrderedDict(
    "default_direct" => Dict(
        :ids => [l.id for l ∈ get_links(case) if isa(l, Direct)],
        :anchor => "default_direct",
        :id => "direct_link",
    ),
    "default_tes" => Dict(
        :ids => [n.id for n ∈ get_nodes(case) if isa(n, AbstractTES)],
        :anchor => "default_tes",
        :id => "default_tes",
    ),
)
test_create_input_files(
    case,
    modeltype,
    joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMHeat"),
    "case_disctrict_heat",
    BaseCase,
    m,
    𝒯;
    default_to_tech,
)
