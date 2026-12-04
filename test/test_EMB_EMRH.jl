# Identify the path for the receding horizon model
data_EMRH = joinpath(pkgdir(EMInp), "test", "data", "EMRH")

# Create a sample test case for the system
𝒯 = TwoLevel(1, 1, SimpleTimes(24, 1); op_per_strat=24)
𝒯ᴵⁿᵛ = strategic_periods(𝒯)
case, modeltype =
    setup_case(data_EMRH, RecHorOperationalModel, 𝒯, BaseCase("case_base"))

case.misc[:horizons] = PeriodHorizons([duration(t) for t ∈ 𝒯], 8, 4)

# Run and solve the model
m = run_model(case, modeltype, optimizer)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

# Extract the required values fom the model
𝒩 = get_nodes(case)
𝒫 = get_products(case)
𝒩 = get_nodes(case)
𝒱 = get_future_value(case)
𝒳_𝒳 = get_couplings(case)
co2_stor = filter(n -> n.id == "co2_storage", 𝒩)[1]
el_stor = filter(n -> n.id == "el_storage", 𝒩)[1]

@testset "Subtypes of existing types" begin
    # Test the initial data and storage behavior
    @test isa(co2_stor, RefStorage{RecedingAccumulating})
    @test isa(data_init(co2_stor), InitData)
    @test EMRH.init_level(co2_stor) == 1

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
    @testset "TypeFutureValue" begin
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

    @testset "StorageValueCuts" begin
        # Extract the future values
        fut_val_time_0 = filter(v -> repr(v) == "fut_val_time_0", 𝒱)[1]
        cuts_0 = EMRH.cuts(fut_val_time_0)
        fut_val_time_24 = filter(v -> repr(v) == "fut_val_time_24", 𝒱)[1]
        cuts_24 = EMRH.cuts(fut_val_time_24)

        # Test the future value implementation
        @test EMRH.weight(fut_val_time_0) == 1
        @test EMRH.time_weight(fut_val_time_0) == 1
        @test EMRH.cuts_time(fut_val_time_0) == 0
        @test EMRH.cut_rhs(cuts_0[1]) == 0
        @test (co2_stor, 50) ∈ EMRH.coefficients(cuts_0[1])
        @test (el_stor, -50) ∈ EMRH.coefficients(cuts_0[1])
        @test (co2_stor, 40) ∈ EMRH.coefficients(cuts_0[2])
        @test (el_stor, -40) ∈ EMRH.coefficients(cuts_0[2])

        @test EMRH.weight(fut_val_time_24) == 1
        @test EMRH.time_weight(fut_val_time_24) == 1
        @test EMRH.cuts_time(fut_val_time_24) == 24

        rhs = [0, 250, 750, 1400, 2150, 2600, 3100]
        @test all(EMRH.cut_rhs(cuts_24[k]) == val for (k, val) ∈ enumerate(rhs))

        coeffs = [100, 80, 60, 40, 20, 10, 0]
        @test all(
            (co2_stor, val) ∈ EMRH.coefficients(cuts_24[k])
        for (k, val) ∈ enumerate(coeffs))
        @test all(
            (el_stor, -val) ∈ EMRH.coefficients(cuts_24[k])
        for (k, val) ∈ enumerate(coeffs))

        # Test that the couplings are correctly included
        @test [get_future_value] ∈ 𝒳_𝒳

        # Test that a coefficient in a CSV file can be a path to a CSV file
        casedata, merge_folder = EMInp.create_casedata(
            data_EMRH,
            RecHorOperationalModel,
            𝒯,
            BaseStoryline(),
            BaseCase("case_base"),
        )
        rm(merge_folder; recursive=true)
        cuts_data = Dict(
            "coefficients" => "Default/stor_cuts/cut_profile_coeffs.csv",
            "bounds" => "Default/stor_cuts/cut_profile_bounds.csv",
        )
        cuts = EMRHExt.create_stor_val_cuts(cuts_data, 𝒩, casedata)
        coeffs = EMRH.coefficients(cuts[1])
        @test (el_stor, -100) ∈ coeffs
        co2_coeff = filter(c -> c[1] == co2_stor, coeffs)[1][2]
        @test isa(co2_coeff, OperationalProfile)
        @test co2_coeff.vals == [100, 90, 80, 70]
    end
end

@testset "Elements of future values" begin
    # Create the case data for creating the future values directly
    casedata, merge_folder = EMInp.create_casedata(
        data_EMRH,
        RecHorOperationalModel,
        𝒯,
        BaseStoryline(),
        BaseCase("case_base"),
    )
    rm(merge_folder; recursive=true)
    𝒳ᵛᵉᶜ = get_elements_vec(case)
    create_fv(fv_data) = EMRHExt.create_future_values(
        𝒳ᵛᵉᶜ,
        casedata,
        EMRHExt.FutureValueDesc(Dict("fv" => fv_data)),
        modeltype,
    )

    # Test the mappings of the type strings of the element supertypes
    @test EMInp.element_type_map(EMB.Node) == EMInp.NODE_MAP
    @test EMInp.element_type_map(EMB.Link) == EMInp.LINK_MAP

    # Test that a future value receives the elements given by the key `element`
    𝒱ᵈ, 𝒱ᵈ_𝒳 = create_fv(Dict("type" => "DummyFutureValue", "element" => "Link"))
    @test 𝒱ᵈ[1].elements == get_links(case)
    @test 𝒱ᵈ_𝒳 == [[get_future_value, get_links]]
    𝒱ᵈ, 𝒱ᵈ_𝒳 = create_fv(Dict("type" => "DummyFutureValue"))
    @test 𝒱ᵈ[1].elements == get_nodes(case)
    @test 𝒱ᵈ_𝒳 == [[get_future_value, get_nodes]]

    # Test the errors for unregistered type strings
    msg =
        "The type string `Nod` of the field `element` is used within a declaration, " *
        "but not registered. Please check that you do not have a typo and that the " *
        "package providing the type is loaded."
    @test_throws ArgumentError(msg) create_fv(
        Dict("type" => "DummyFutureValue", "element" => "Nod"),
    )
    msg =
        "The type string `RefSourc` of the field `element_type` is used within a " *
        "declaration, but not registered. Please check that you do not have a typo and " *
        "that the package providing the type is loaded."
    @test_throws ArgumentError(msg) create_fv(
        Dict(
            "type" => "TypeFutureValue",
            "element_type" => "RefSourc",
            "future_value" => Dict("cap_use" => 1),
        ),
    )

    # Test the error for elements that are not included in the case
    msg =
        "The future value `fv` uses the element `Area`, but the case does not include " *
        "elements of the type `Area`."
    @test_throws ArgumentError(msg) create_fv(
        Dict("type" => "DummyFutureValue", "element" => "Area"),
    )

    # Test the errors for elements that are not supported by the future value types
    msg =
        "The future value `fv` of the type `TypeFutureValue` uses the element `Link`. " *
        "`EnergyModelsRecedingHorizon` only supports future values of this type for nodes."
    @test_throws ArgumentError(msg) create_fv(
        Dict(
            "type" => "TypeFutureValue",
            "element" => "Link",
            "element_type" => "Direct",
            "future_value" => Dict("cap_use" => 1),
        ),
    )
    msg =
        "The future value `fv` of the type `StorageValueCuts` uses the element `Link`. " *
        "Storage value cuts are only defined for storage nodes."
    @test_throws ArgumentError(msg) create_fv(
        Dict("type" => "StorageValueCuts", "element" => "Link"),
    )

    # Test the error for coefficients of nodes that are not storage nodes
    msg =
        "The storage value cuts `fv` include coefficients of the nodes `source_ng`, " *
        "which are not storage nodes."
    @test_throws ArgumentError(msg) create_fv(
        Dict(
            "type" => "StorageValueCuts",
            "time" => 0,
            "weight" => 1,
            "cuts" => [
                Dict(
                    "coefficients" => Dict("co2_storage" => 1, "source_ng" => 1),
                    "bound" => 0,
                ),
            ],
        ),
    )
end

@testset "Initial data in other models" begin
    # Test that the initial data is ignored with a warning in an `OperationalModel`
    # The warning is only shown once, although two nodes have initial data
    msg =
        "The extension data `InitialData` is only used with a `RecHorOperationalModel`. " *
        "It is ignored for the model type `OperationalModel`."
    case_op, _ = @test_logs (:warn, msg) setup_case(
        data_EMRH,
        OperationalModel,
        𝒯,
        BaseCase("case_base"),
    )
    co2_stor_op = filter(n -> n.id == "co2_storage", get_nodes(case_op))[1]
    @test !any(isa(data, InitData) for data ∈ node_data(co2_stor_op))
end

@testset "Writing input files" begin
    # Writing input files is not implemented for receding horizon models
    msg =
        "Writing input files is not implemented for the model type " *
        "`RecHorOperationalModel`."
    @test_throws ArgumentError(msg) create_input_files(case, modeltype, "")
end
