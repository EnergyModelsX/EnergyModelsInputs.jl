# Identify the path for the receding horizon model
data_EMRH = joinpath(pkgdir(EMInp), "test", "data", "EMRH")

# Create a sample test case for the system
𝒯 = TwoLevel(1, 1, SimpleTimes(24, 1); op_per_strat=24)
𝒯ᴵⁿᵛ = strategic_periods(𝒯)
case, modeltype =
    setup_case(data_EMRH, RecHorOperationalModel, 𝒯, GeoBaseCase("case_geo"))

case.misc[:horizons] = PeriodHorizons([duration(t) for t ∈ 𝒯], 8, 4)

# Run and solve the model
m = run_model(case, modeltype, optimizer)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

# Extract the required values fom the model
𝒩 = get_nodes(case)
𝒫 = get_products(case)
𝒩 = get_nodes(case)
𝒜 = get_areas(case)
ℒᵗʳᵃⁿˢ = get_transmissions(case)
ℳ = modes(ℒᵗʳᵃⁿˢ)
𝒱 = get_future_value(case)
𝒳_𝒳 = get_couplings(case)

@testset "Subtypes of existing types" begin
    # Test the initial data and storage behavior
    stor = filter(n -> occursin("co2_storage", n.id), 𝒩)[1]
    @test isa(stor, RefStorage{RecedingAccumulating})
    @test isa(data_init(stor), InitData)
    @test EMRH.init_level(stor) == 1

    # Test the modeltype
    ng = filter(p -> p.id == "ng", 𝒫)[1]
    co2 = filter(p -> p.id == "CO2", 𝒫)[1]
    @test isa(modeltype, RecHorOperationalModel)
    @test isempty(setdiff([ng, co2], keys(emission_limit(modeltype))))
    @test isempty(setdiff(keys(emission_limit(modeltype)), [ng, co2]))
    @test emission_limit(modeltype, ng).val == 1e6
    @test emission_limit(modeltype, co2).val == 450

    @test isempty(setdiff([ng, co2], keys(emission_price(modeltype))))
    @test isempty(setdiff(keys(emission_price(modeltype)), [ng, co2]))
    @test emission_price(modeltype, ng).val == 0
    @test emission_price(modeltype, co2).val == 30
end


@testset "FutureValue types" begin
    # Extract the future values
    fut_val_RefSource = filter(v -> repr(v) == "fut_val_RefSource", 𝒱)[1]
    fut_val_RefSink = filter(v -> repr(v) == "fut_val_RefSink", 𝒱)[1]

    # Test the future value implementation
    @test EMRH.element_type(fut_val_RefSource) == RefSource
    @test EMRH.element_type(fut_val_RefSink) == RefSink
    @test EMRH.coefficients(fut_val_RefSource) == Dict(:cap_use => -2)
    @test EMRH.coefficients(fut_val_RefSink) == Dict(:cap_use => 10)

    # Test that the couplings are correctly included
    @test [get_future_value, get_nodes] ∈ 𝒳_𝒳 || [get_nodes, get_future_value] ∈ 𝒳_𝒳
end

@testset "Elements of future values" begin
    # Test the mapping of the type strings of areas
    @test EMInp.element_type_map(Area) == EMGExt.AREA_MAP

    # Test that a future value receives the areas
    casedata, merge_folder = EMInp.create_casedata(
        data_EMRH,
        RecHorOperationalModel,
        𝒯,
        BaseStoryline(),
        GeoBaseCase("case_geo"),
    )
    rm(merge_folder; recursive=true)
    desc = EMRHExt.FutureValueDesc(
        Dict("fv" => Dict("type" => "DummyFutureValue", "element" => "Area")),
    )
    𝒱ᵈ, 𝒱ᵈ_𝒳 =
        EMRHExt.create_future_values(get_elements_vec(case), casedata, desc, modeltype)
    @test 𝒱ᵈ[1].elements == 𝒜
    @test 𝒱ᵈ_𝒳 == [[get_future_value, get_areas]]

    # Test the errors for areas, as they are not supported by the future value types
    create_fv(fv_data) = EMRHExt.create_future_values(
        get_elements_vec(case),
        casedata,
        EMRHExt.FutureValueDesc(Dict("fv" => fv_data)),
        modeltype,
    )
    msg =
        "The future value `fv` of the type `TypeFutureValue` uses the element `Area`. " *
        "`EnergyModelsRecedingHorizon` only supports future values of this type for nodes."
    @test_throws ArgumentError(msg) create_fv(
        Dict(
            "type" => "TypeFutureValue",
            "element" => "Area",
            "element_type" => "RefArea",
            "future_value" => Dict("cap_use" => 1),
        ),
    )
    msg =
        "The future value `fv` of the type `StorageValueCuts` uses the element `Area`. " *
        "Storage value cuts are only defined for storage nodes."
    @test_throws ArgumentError(msg) create_fv(
        Dict("type" => "StorageValueCuts", "element" => "Area"),
    )
end
