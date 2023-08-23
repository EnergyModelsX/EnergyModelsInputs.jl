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

casedata, products, merge_folder = CEM.create_casedata(datafolder,sl, "CaseDesc", CEM.case, CEM.T)

casedata = CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(merge_folder, "CaseDesc", sl),
    CEM.T,
    products,
    CEM.read_globaldata(merge_folder, products, CEM.T, sl),
    Dict("" => CEM.EmptyExtraCaseData()),
)

modeltype = IM.InvestmentModel(casedata.GlobalData["Emission_Limit"],casedata.GlobalData["Emission_Price"],
    products[4],casedata.GlobalData["Discount_Rate"])

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Investment Data" begin
    for i in 2:4
        @test !isempty(filter(x -> isa(x,IM.InvData), case[:nodes][i].Data))
    end
    @test filter(x -> isa(x,IM.InvData), case[:nodes][2].Data)[1].Capex_cap == FixedProfile(600)
    @test filter(x -> isa(x,IM.InvData), case[:nodes][3].Data)[1].Inv_mode == IM.ContinuousInvestment()
    @test filter(x -> isa(x,IM.InvData), case[:nodes][4].Data)[1].Life_mode == IM.UnlimitedLife()
end;

