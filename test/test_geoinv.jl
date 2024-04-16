storyline = CEM.RefStoryline("Storyline_Test")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
case = CEM.BaseCase()
casedata, merge_folder =
    CEM.create_casedata_geo(datafolder, storyline, "GeoCaseDesc", case, T)

modeltype = InvestmentModel(
    CEM.global_data(casedata)["Emission_Limit"],
    CEM.global_data(casedata)["Emission_Price"],
    CEM.products(casedata)[4],
    CEM.global_data(casedata)["Discount_Rate"],
)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Inv Geography Data" begin
    @test "OverheadLine_50MW_Bergen_Trondheim" ∈
          [x.id for x ∈ case[:transmission][3].modes]
    @test "LNG_Ship_100MW_Bergen_Trondheim" ∈ [x.id for x ∈ case[:transmission][3].modes]

    for tm ∈ case[:transmission][3].modes
        @test !isempty(filter(x -> isa(x, TransInvData), tm.data))

        if tm.id == "OverheadLine_50MW_Bergen_Trondheim"
            @test filter(x -> isa(x, TransInvData), tm.data)[1].trans_max_inst.val == 1000
            @test isnothing(filter(x -> isa(x, TransInvData), tm.data)[1].trans_start)
            @test filter(x -> isa(x, TransInvData), tm.data)[1].inv_mode ==
                  ContinuousInvestment()

        elseif tm.id == "LNG_Ship_100MW_Bergen_Trondheim"
            @test filter(x -> isa(x, TransInvData), tm.data)[1].trans_min_add.val == 20
            @test filter(x -> isa(x, TransInvData), tm.data)[1].trans_start == 0
            @test filter(x -> isa(x, TransInvData), tm.data)[1].inv_mode ==
                  DiscreteInvestment()
        end
    end
end;
