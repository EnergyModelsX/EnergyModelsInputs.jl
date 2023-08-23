import ..EMB
import ..CEM
import ..MOI
import ..termination_status
import ..FixedProfile
import ..StrategicFixedProfile
import ..datafolder
import ..optimizer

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

modeltype = EMB.OperationalModel(casedata.GlobalData["Emission_Limit"],products[4])

#CEM.create_case(modeltype,datafolder,CEM.casedata)

m, case = CEM.run_model(modeltype, optimizer, merge_folder, casedata)

# Test for solving the model
@test termination_status(m) == MOI.OPTIMAL

@testset "Reading Data" begin
    # General tests of proper type attribution
    @test typeof(case[:nodes][2]) == EMB.RefSource
    @test typeof(case[:nodes][3]) == EMB.RefNetworkEmissions
    @test typeof(case[:nodes][4]) == EMB.RefNetwork
    @test typeof(case[:nodes][5]) == EMB.RefSink

    # Tests for correct data transformation
    @test case[:nodes][2].Cap == FixedProfile(Float64(1e12))
    @test case[:nodes][3].Opex_var == FixedProfile(5.5)
    #@test case[:nodes][4].Cap==StrategicFixedProfile([10,15,20,30])
    @test sum(case[:nodes][4].Cap[t] == StrategicFixedProfile([10, 15, 20, 30])[t] for t in case[:T]) == length(case[:T])
    @test case[:nodes][5].Penalty[:Surplus].vals==20
    @test "NG" ∈ [x.id for x in keys(case[:global_data]["Emission_Limit"])]
    @test "CO2" ∈ [x.id for x in keys(case[:global_data]["Emission_Limit"])]
    @test Int(1e6) ∈ [x.vals for x in values(case[:global_data]["Emission_Limit"])]
    @test [450,400,350,300] ∈ [x.vals for x in values(case[:global_data]["Emission_Limit"])]
end;
