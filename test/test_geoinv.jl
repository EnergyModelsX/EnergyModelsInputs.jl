sl = CEM.Storyline("Storyline_Test")

casedata, merge_folder = CEM.create_casedata_geo(datafolder,sl, "GeoCaseDesc", CEM.case, CEM.T)

modeltype = EMI.InvestmentModel(casedata.GlobalData["Emission_Limit"],casedata.GlobalData["Emission_Price"],
    casedata.Products[4],casedata.GlobalData["Discount_Rate"])

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL


@testset "Inv Geography Data" begin

    @test "OverheadLine_50MW_Bergen_Trondheim" in [x.id for x in case[:transmission][3].modes]
    @test "LNG_Ship_100MW_Bergen_Trondheim" in [x.id for x in case[:transmission][3].modes]

    for tm in case[:transmission][3].modes
        @test !isempty(filter(x -> isa(x,EMI.TransInvData), tm.data))
        
        if tm.id == "OverheadLine_50MW_Bergen_Trondheim"
            @test filter(x -> isa(x,EMI.TransInvData), tm.data)[1].trans_max_inst.val == 1000
            @test filter(x -> isa(x,EMI.TransInvData), tm.data)[1].trans_start == nothing
            @test filter(x -> isa(x,EMI.TransInvData), tm.data)[1].inv_mode == EMI.ContinuousInvestment()

        elseif tm.id == "LNG_Ship_100MW_Bergen_Trondheim"
            @test filter(x -> isa(x,EMI.TransInvData), tm.data)[1].trans_min_add.val == 20
            @test filter(x -> isa(x,EMI.TransInvData), tm.data)[1].trans_start == 0
            @test filter(x -> isa(x,EMI.TransInvData), tm.data)[1].inv_mode == EMI.DiscreteInvestment()
        end
    end
end;