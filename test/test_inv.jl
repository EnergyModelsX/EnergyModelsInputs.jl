storyline = CEM.RefStoryline("Storyline_Test")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
case = CEM.BaseCase()
casedata, merge_folder = CEM.create_casedata(datafolder, storyline, "CaseDesc", case, T)

modeltype = InvestmentModel(
    CEM.global_data(casedata)["Emission_Limit"],
    CEM.global_data(casedata)["Emission_Price"],
    CEM.products(casedata)[4],
    CEM.global_data(casedata)["Discount_Rate"],
)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Investment Data" begin
    for i ∈ 2:4
        @test !isempty(filter(x -> isa(x, InvData), case[:nodes][i].data))
    end
    @test filter(x -> isa(x, InvData), case[:nodes][2].data)[1].capex_cap ==
          FixedProfile(600)
    @test filter(x -> isa(x, InvData), case[:nodes][3].data)[1].inv_mode ==
          ContinuousInvestment()
    @test filter(x -> isa(x, InvData), case[:nodes][4].data)[1].life_mode == UnlimitedLife()
end;
