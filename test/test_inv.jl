import ..EMB
import ..CEM
import ..MOI
import ..FixedProfile
import ..termination_status
import ..datafolder
import ..optimizer

using EnergyModelsInvestments
const IM = EnergyModelsInvestments

sl = CEM.Storyline("Storyline_Test")
casedata = CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(datafolder, "CaseDesc", sl),
    CEM.T,
    Dict("" => CEM.EmptyExtraCaseData()),
)

modeltype = IM.InvestmentModel()

m, case = CEM.run_model(modeltype, optimizer, datafolder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Investment Data" begin
    for i in 2:4
        @test "InvestmentModels" in keys(case[:nodes][i].Data)
    end
    @test case[:nodes][2].Data["InvestmentModels"].Capex_Cap == FixedProfile(600)
    @test case[:nodes][3].Data["InvestmentModels"].Inv_mode == IM.ContinuousInvestment()
    @test case[:nodes][4].Data["InvestmentModels"].Life_mode == IM.UnlimitedLife()
end;

