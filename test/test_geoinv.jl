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

casedata, products, merge_folder = CEM.create_casedata(datafolder,sl, "GeoCaseDesc", CEM.case, CEM.T)

casedata = CEM.CaseData(
    CEM.case,
    sl,
    CEM.read_CaseDesc(merge_folder,"GeoCaseDesc",sl),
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


@testset "Inv Geography Data" begin

    @test "OverheadLine_50MW_Bergen_Trondheim" in [x.Name for x in case[:transmission][3].Modes]
    @test "LNG_Ship_100MW_Bergen_Trondheim" in [x.Name for x in case[:transmission][3].Modes]

    for tm in case[:transmission][3].Modes
        @test !isempty(filter(x -> isa(x,IM.TransInvData), tm.Data))
        
        if tm.Name == "OverheadLine_50MW_Bergen_Trondheim"
            @test filter(x -> isa(x,IM.TransInvData), tm.Data)[1].Trans_max_inst.vals == 1000
            @test filter(x -> isa(x,IM.TransInvData), tm.Data)[1].Trans_start == nothing
            @test filter(x -> isa(x,IM.TransInvData), tm.Data)[1].Inv_mode == IM.ContinuousInvestment()

        elseif tm.Name == "LNG_Ship_100MW_Bergen_Trondheim"
            @test filter(x -> isa(x,IM.TransInvData), tm.Data)[1].Trans_min_add.vals == 20
            @test filter(x -> isa(x,IM.TransInvData), tm.Data)[1].Trans_start == 0
            @test filter(x -> isa(x,IM.TransInvData), tm.Data)[1].Inv_mode == IM.DiscreteInvestment()
        end
    end
end;