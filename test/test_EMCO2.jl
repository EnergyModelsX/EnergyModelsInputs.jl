# Create the case and run the case study
𝒯 = TwoLevel(4, 1, SimpleTimes(12, 2); op_per_strat=8760.0)
casetype = BaseCase("case")
type_of_model = OperationalModel

m, case, modeltype = setup_case_model(
    joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMCO2"),
    type_of_model,
    𝒯,
    casetype,
)

# Extract the individual resources
𝒫 = get_products(case)
power = filter(x -> x.id == "Power", 𝒫)[1]
co2_proxy = filter(x -> x.id == "CO2_proxy", 𝒫)[1]
co2 = filter(x -> x.id == "co2", 𝒫)[1]
ng = filter(x -> x.id == "NG", 𝒫)[1]

# Extract sum other properties
𝒩 = get_nodes(case)
ℒ = get_links(case)

@testset "Link connections" begin
    co2_source = filter(x -> x.id == "co2_source", 𝒩)[1]
    ng_source = filter(x -> x.id == "ng_source", 𝒩)[1]
    co2_stor = filter(x -> x.id == "co2_storage", 𝒩)[1]
    ccgt = filter(x -> x.id == "ccgt", 𝒩)[1]
    ccs_unit = filter(x -> x.id == "ccs_retrofit", 𝒩)[1]
    el_dem = filter(x -> x.id == "electricity_demand", 𝒩)[1]

    # Test all links
    l = filter(x -> x.id == "ng_source-ccgt", ℒ)[1]
    @test l.from == ng_source
    @test l.to == ccgt

    l = filter(x -> x.id == "ng_source-ccs_retrofit", ℒ)[1]
    @test l.from == ng_source
    @test l.to == ccs_unit

    l = filter(x -> x.id == "ccgt-electricity_demand", ℒ)[1]
    @test l.from == ccgt
    @test l.to == el_dem

    l = filter(x -> x.id == "ccgt-ccs_retrofit", ℒ)[1]
    @test l.from == ccgt
    @test l.to == ccs_unit

    l = filter(x -> x.id == "ccgt-co2_storage", ℒ)[1]
    @test l.from == ccgt
    @test l.to == co2_stor

    l = filter(x -> x.id == "ccs_retrofit-co2_storage", ℒ)[1]
    @test l.from == ccs_unit
    @test l.to == co2_stor

    l = filter(x -> x.id == "co2_source-co2_storage", ℒ)[1]
    @test l.from == co2_source
    @test l.to == co2_stor
end

@testset "Setup and optimization" begin
    # Solve the case
    set_optimizer(m, optimizer)
    optimize!(m)

    # Extract some nodes
    co2_source = filter(x -> x.id == "co2_source", 𝒩)[1]
    co2_stor = filter(x -> x.id == "co2_storage", 𝒩)[1]
    ccgt = filter(x -> x.id == "ccgt", 𝒩)[1]
    ccs_unit = filter(x -> x.id == "ccs_retrofit", 𝒩)[1]

    # Test for solving the model
    @test termination_status(m) == MOI.OPTIMAL

    # Test that the CO₂ source and produces at the maximum for all periods
    @test all(value.(m[:cap_use][co2_source, t]) ≈ 10 for t ∈ 𝒯)

    # Test that the CCGT produces in all periods and CO₂ is captured
    @test all(value.(m[:cap_use][ccgt, t]) > 500 for t ∈ 𝒯)
    @test sum(value.(m[:cap_use][ccs_unit, t]) for t ∈ 𝒯) > 100*12*4

    # Test that the CO₂ is charging in all periods
    @test all(value.(m[:stor_charge_use][co2_stor, t]) > 10 for t ∈ 𝒯)

    # Test that there is no availability node
    @test isempty(filter(n -> isa(n, Availability), 𝒩))
end

@testset "CO2Source" begin
    n = filter(x -> x.id == "co2_source", 𝒩)[1]

    # Test the standard fields
    @test capacity(n) == FixedProfile(10)
    @test opex_var(n) == FixedProfile(-100)
    @test opex_fixed(n) == FixedProfile(0)
    @test outputs(n) == [co2]
    @test outputs(n, co2) == 1
    @test isempty(node_data(n))
end

@testset "CO2Storage" begin
    n = filter(x -> x.id == "co2_storage", 𝒩)[1]

    # Test the standard fields
    @test capacity(level(n)) == FixedProfile(1e8)
    @test opex_fixed(level(n)) == FixedProfile(10)
    @test capacity(charge(n)) == FixedProfile(200)
    @test opex_var(charge(n)) == FixedProfile(6)
    @test storage_resource(n) == co2
    @test isempty(setdiff(inputs(n), [co2, power]))
    @test inputs(n, co2) == 1
    @test inputs(n, power) == 0.02
    @test isempty(node_data(n))
end

@testset "RefNetworkNodeRetrofit" begin
    n = filter(x -> x.id == "ccgt", 𝒩)[1]
    data = node_data(n)
    em_data = data[1]

    # Test the standard fields
    @test capacity(n) == FixedProfile(550)
    @test opex_var(n) == FixedProfile(5.5)
    @test opex_fixed(n) == FixedProfile(0.5)
    @test isempty(setdiff(inputs(n), [ng]))
    @test inputs(n, ng) == 1.66
    @test isempty(setdiff(keys(n.output), [power]))
    @test isempty(setdiff(outputs(n), [power, co2_proxy]))
    @test outputs(n, power) == 1

    # Test the emisisons data
    @test !isempty(data)
    @test isa(em_data, CaptureEnergyEmissions)
    @test co2_capture(em_data) == 1
    @test process_emissions(em_data, co2) == FixedProfile(0)
    @test process_emissions(em_data, ng) == FixedProfile(0)
end

@testset "CCSRetroFit" begin
    n = filter(x -> x.id == "ccs_retrofit", 𝒩)[1]
    data = node_data(n)
    em_data = data[1]

    # Test the standard fields
    @test capacity(n) == FixedProfile(200)
    @test opex_var(n) == FixedProfile(5.5)
    @test opex_fixed(n) == FixedProfile(0.5)
    @test isempty(setdiff(inputs(n), [co2_proxy, ng]))
    @test inputs(n, ng) == 1
    @test isempty(setdiff(outputs(n), [co2]))

    # Test the emisisons data
    @test !isempty(data)
    @test isa(em_data, CaptureFlueGas)
    @test co2_capture(em_data) == 0.9
    @test process_emissions(em_data, co2) == FixedProfile(0)
    @test process_emissions(em_data, ng) == FixedProfile(0)
end

default_to_tech::OrderedDict{String,Dict} = OrderedDict(
    "default_direct" => Dict(
        :ids => [l.id for l ∈ get_links(case)],
        :anchor => "default_direct",
        :id => "direct_link",
    ),
)
test_create_input_files(
    case,
    modeltype,
    joinpath(pkgdir(EnergyModelsInputs), "test", "data", "EMHeat"),
    "case",
    BaseCase,
    m,
    𝒯;
    default_to_tech,
)
