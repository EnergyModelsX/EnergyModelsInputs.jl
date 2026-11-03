# Create a sample test case for the system
𝒯 = TwoLevel(4, 1, SimpleTimes(24, 1))
𝒯ᴵⁿᵛ = strategic_periods(𝒯)
m, case, modeltype = setup_case_model(datafolder, InvestmentModel, 𝒯, BaseCase("case_base"))

# Run and solve the model
set_optimizer(m, optimizer)
optimize!(m)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

# Extract the required values fom the model
𝒫 = get_products(case)
𝒩 = get_nodes(case)
ℒ = get_links(case)

# Extract the individual nodes
source_ng = filter(n -> n.id == "source_ng", 𝒩)[1]
ng_ccgt_a = filter(n -> n.id == "ng_ccgt_a", 𝒩)[1]
ng_ccgt_b = filter(n -> n.id == "ng_ccgt_b", 𝒩)[1]
ng_ccgt_c = filter(n -> n.id == "ng_ccgt_c", 𝒩)[1]
ng_ccgt_d = filter(n -> n.id == "ng_ccgt_d", 𝒩)[1]
ng_ccgt_e = filter(n -> n.id == "ng_ccgt_e", 𝒩)[1]
bat_a = filter(n -> n.id == "battery_a", 𝒩)[1]
bat_b = filter(n -> n.id == "battery_b", 𝒩)[1]

# Extract the resources
coal = filter(p -> p.id == "coal", 𝒫)[1]
power = filter(p -> p.id == "power", 𝒫)[1]
ng = filter(p -> p.id == "ng", 𝒫)[1]
co2 = filter(p -> p.id == "CO2", 𝒫)[1]

@testset "SingleInvData" begin
    # StartInvData, DiscreteInvestment, RollingLife
    inv_data = investment_data(source_ng)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, StartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(600)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(1e12)
    @test all(EMI.start_cap(source_ng, t_inv, emi_inv_data, :cap) == 20 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) == DiscreteInvestment(FixedProfile(5))
    @test EMI.lifetime_mode(emi_inv_data) == RollingLife(FixedProfile(15))

    # StartInvData, ContinuousInvestment, UnlimitedLife
    inv_data = investment_data(ng_ccgt_a)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, StartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(600)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(50)
    @test all(EMI.start_cap(ng_ccgt_a, t_inv, emi_inv_data, :cap) == 20 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) ==
          ContinuousInvestment(FixedProfile(0), FixedProfile(10))
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()

    # NoStartInvData, SemiContinuous, UnlimitedLife
    inv_data = investment_data(ng_ccgt_b)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, NoStartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(400)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(200)
    prof = StrategicProfile([10, 15, 20, 30])
    @test all(
        EMI.start_cap(ng_ccgt_b, t_inv, emi_inv_data, :cap) == prof[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ
    )
    @test EMI.investment_mode(emi_inv_data) ==
          SemiContinuousInvestment(FixedProfile(10), FixedProfile(200))
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()

    # StartInvData, BinaryInvestment, PeriodLife
    inv_data = investment_data(ng_ccgt_c)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, StartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(300)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(150)
    @test all(EMI.start_cap(ng_ccgt_c, t_inv, emi_inv_data, :cap) == 0 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) == BinaryInvestment(FixedProfile(25))
    @test EMI.lifetime_mode(emi_inv_data) == PeriodLife(FixedProfile(15))

    # StartInvData, BinaryInvestment, PeriodLife
    inv_data = investment_data(ng_ccgt_d)
    emi_inv_data = inv_data.cap
    inv_mode = EMI.investment_mode(emi_inv_data)
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, StartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(450)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(35)
    @test all(EMI.start_cap(ng_ccgt_d, t_inv, emi_inv_data, :cap) == 0 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test isa(inv_mode, FixedInvestment)
    prof = StrategicProfile([25, 30, 35, 35])
    @test all(inv_mode.cap[t_inv] == prof[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.lifetime_mode(emi_inv_data) == StudyLife(FixedProfile(15))

    # NoStartInvData, BinaryInvestment, PeriodLife
    inv_data = investment_data(ng_ccgt_e)
    emi_inv_data = inv_data.cap
    @test isa(inv_data, SingleInvData)
    @test isa(emi_inv_data, NoStartInvData)
    @test EMI.capex(emi_inv_data) == FixedProfile(450)
    @test EMI.max_installed(emi_inv_data) == FixedProfile(35)
    @test all(EMI.start_cap(ng_ccgt_e, t_inv, emi_inv_data, :cap) == 25 for t_inv ∈ 𝒯ᴵⁿᵛ)
    @test EMI.investment_mode(emi_inv_data) ==
          SemiContinuousOffsetInvestment(
        FixedProfile(0),
        FixedProfile(200),
        FixedProfile(65),
    )
    @test EMI.lifetime_mode(emi_inv_data) == UnlimitedLife()
end;

@testset "StorageInvData" begin
    # Node with both charge and level capacity
    inv_data = investment_data(bat_a)
    @test isa(inv_data, StorageInvData)
    @test isnothing(inv_data.discharge)

    # Charge: NoStartInvData, ContinuousInvestment, UnlimitedLife
    @test isa(inv_data.charge, NoStartInvData)
    @test EMI.capex(inv_data.charge) == FixedProfile(600)
    @test EMI.max_installed(inv_data.charge) == FixedProfile(200)
    @test EMI.max_add(inv_data.charge) == FixedProfile(200)
    @test EMI.min_add(inv_data.charge) == FixedProfile(10)
    @test EMI.investment_mode(inv_data.charge) ==
          ContinuousInvestment(FixedProfile(10), FixedProfile(200))
    @test EMI.lifetime_mode(inv_data.charge) == UnlimitedLife()

    # Level: NoStartInvData, ContinuousInvestment, UnlimitedLife
    @test isa(inv_data.level, NoStartInvData)
    @test EMI.capex(inv_data.level) == FixedProfile(50)
    @test EMI.max_installed(inv_data.level) == FixedProfile(200)
    @test EMI.max_add(inv_data.level) == FixedProfile(200)
    @test EMI.min_add(inv_data.level) == FixedProfile(0)
    @test EMI.investment_mode(inv_data.level) ==
          ContinuousInvestment(FixedProfile(0), FixedProfile(200))
    @test EMI.lifetime_mode(inv_data.level) == UnlimitedLife()

    # Node with only level capacity
    inv_data = investment_data(bat_b)
    @test isa(inv_data, StorageInvData)
    @test isnothing(inv_data.charge)
    @test isnothing(inv_data.discharge)

    # Level: NoStartInvData, ContinuousInvestment, UnlimitedLife
    @test isa(inv_data.level, NoStartInvData)
    @test EMI.capex(inv_data.level) == FixedProfile(50)
    @test EMI.max_installed(inv_data.level) == FixedProfile(200)
    @test EMI.max_add(inv_data.level) == FixedProfile(200)
    @test EMI.min_add(inv_data.level) == FixedProfile(0)
    @test EMI.investment_mode(inv_data.level) ==
          ContinuousInvestment(FixedProfile(0), FixedProfile(200))
    @test EMI.lifetime_mode(inv_data.level) == UnlimitedLife()
end

@testset "InvestmentModel" begin
    # Check the model type
    @test isempty(setdiff([ng, co2], keys(emission_limit(modeltype))))
    @test isempty(setdiff(keys(emission_limit(modeltype)), [ng, co2]))
    @test emission_limit(modeltype, ng).val == 1e6
    prof = StrategicProfile([450, 400, 350, 300])
    @test all(
        emission_limit(modeltype, co2, t_inv) == prof[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ
    )

    @test isempty(setdiff([ng, co2], keys(emission_price(modeltype))))
    @test isempty(setdiff(keys(emission_price(modeltype)), [ng, co2]))
    @test emission_price(modeltype, ng).val == 0
    prof = StrategicProfile([30, 60, 100, 150])
    @test all(
        emission_price(modeltype, co2, first(t_inv)) == prof[t_inv] for t_inv ∈ 𝒯ᴵⁿᵛ
    )

    @test discount_rate(modeltype) == 0.07
end

default_to_tech::OrderedDict{String,Dict} = OrderedDict(
    "default_source_ng" => Dict(
        :ids => ["source_ng"],
        :anchor => "default_source_ng",
        :id => "NGSource",
    ),
    "default_demand_el" => Dict(
        :ids => ["demand_el"],
        :anchor => "default_demand_el",
        :id => "default_demand_el",
    ),
    "default_co2_storage" => Dict(
        :ids => ["co2_storage"],
        :anchor => "default_co2_storage",
        :id => "default_co2_storage",
    ),
    "default_ccgt_ccs" => Dict(
        :ids => ["ng_ccgt_a", "ng_ccgt_b", "ng_ccgt_c", "ng_ccgt_d", "ng_ccgt_e"],
        :anchor => "default_ccgt_ccs",
        :id => "default_ccgt_ccs",
    ),
    "default_battery" => Dict(
        :ids => ["battery_a", "battery_b"],
        :anchor => "default_battery",
        :id => "default_battery",
    ),
    "default_direct" => Dict(
        :ids => [l.id for l ∈ get_links(case)],
        :anchor => "default_direct",
        :id => "direct_link",
    ),
)
test_create_input_files(
    case,
    modeltype,
    datafolder,
    "case_base",
    BaseCase,
    m,
    𝒯;
    default_to_tech,
)
