import ..EMB
import ..CEM
import ..MOI
import ..termination_status
import ..datafolder
import ..optimizer

using EnergyModelsInvestments
using EnergyModelsGeography
const IM = EnergyModelsInvestments
const GEO = EnergyModelsGeography

sl = CEM.Storyline("Storyline_Test")
casedata = CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(datafolder,"GeoCaseDesc",sl),
    CEM.T,
    Dict("" => CEM.EmptyExtraCaseData()),
)

modeltype = IM.InvestmentModel()

m, case = CEM.run_model(modeltype, optimizer, datafolder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL


@testset "Inv Geography Data" begin
    @test "InvestmentModels" in keys(case[:transmission][3].Data)
    for k ∈ case[:transmission][3].Modes
        if k.Name == "OverheadLine_50MW"
            @test EMB.EmptyData() == case[:transmission][3].Data["InvestmentModels"][k]

        elseif k.Name == "LNG_Ship_100MW"
            @test case[:transmission][3].Data["InvestmentModels"][k].Trans_min_add.vals == 20
            @test case[:transmission][3].Data["InvestmentModels"][k].Trans_start == 0
            @test case[:transmission][3].Data["InvestmentModels"][k].Inv_mode == IM.IntegerInvestment()
            
        end
    end
end;