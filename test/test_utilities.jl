# Testset for testing that the time profiles are correctly created
@testset "Time profiles" begin
    dir_src = joinpath(pkgdir(EMInp), "test", "data", "utils")
    prof_dict(type, vals) = Dict("type" => type, "values" => vals)

    # OperationalProfile
    function test_op(ts)
        tp_read = time_profile("t_op.csv", ts, dir_src)
        tp_dict = time_profile(prof_dict("operational", [1, 2, 3, 4]), ts, "")
        tp_hard = OperationalProfile([1, 2, 3, 4])
        @test isa(tp_read, OperationalProfile{Int64})
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(tp_dict, OperationalProfile{Int64})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # StrategicProfile{OperationalProfile}
    function test_spop(ts)
        tp_read = time_profile("t_spop.csv", ts, dir_src)
        prof = prof_dict(
            "strategic",
            [prof_dict("operational", [10sp + op for op ∈ 1:4]) for sp ∈ 1:4],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            OperationalProfile([11, 12, 13, 14]),
            OperationalProfile([21, 22, 23, 24]),
            OperationalProfile([31, 32, 33, 34]),
            OperationalProfile([41, 42, 43, 44]),
        ])
        @test isa(tp_read, StrategicProfile{Int64,OperationalProfile{Int64}})
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(tp_dict, StrategicProfile{Int64,OperationalProfile{Int64}})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # ScenarioProfile{FixedProfile}
    function test_scp(ts)
        tp_read = time_profile("t_scp.csv", ts, dir_src)
        tp_dict = time_profile(prof_dict("scenario", [1, 2]), ts, "")
        tp_hard = ScenarioProfile([
            FixedProfile(1),
            FixedProfile(2),
        ])
        @test isa(tp_read, ScenarioProfile{Int64,FixedProfile{Int64}})
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(tp_dict, ScenarioProfile{Int64,FixedProfile{Int64}})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # ScenarioProfile{OperationalProfile}
    function test_scpop(ts)
        tp_read = time_profile("t_scpop.csv", ts, dir_src)
        prof = prof_dict(
            "scenario",
            [prof_dict("operational", [10scp + op for op ∈ 1:4]) for scp ∈ 1:2],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = ScenarioProfile([
            OperationalProfile([11, 12, 13, 14]),
            OperationalProfile([21, 22, 23, 24]),
        ])
        @test isa(tp_read, ScenarioProfile{Int64,OperationalProfile{Int64}})
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(tp_dict, ScenarioProfile{Int64,OperationalProfile{Int64}})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # StrategicProfile{ScenarioProfile{FixedProfile}}
    function test_spscp(ts)
        tp_read = time_profile("t_spscp.csv", ts, dir_src)
        prof = prof_dict(
            "strategic",
            [prof_dict("scenario", [10sp + scp for scp ∈ 1:2]) for sp ∈ 1:4],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            ScenarioProfile([FixedProfile(11), FixedProfile(12)]),
            ScenarioProfile([FixedProfile(21), FixedProfile(22)]),
            ScenarioProfile([FixedProfile(31), FixedProfile(32)]),
            ScenarioProfile([FixedProfile(41), FixedProfile(42)]),
        ])
        @test isa(
            tp_read,
            StrategicProfile{Int64,ScenarioProfile{Int64,FixedProfile{Int64}}},
        )
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(
            tp_dict,
            StrategicProfile{Int64,ScenarioProfile{Int64,FixedProfile{Int64}}},
        )
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # StrategicProfile{ScenarioProfile{FixedProfile}}
    function test_spscpop(ts)
        tp_read = time_profile("t_spscpop.csv", ts, dir_src)
        prof = prof_dict(
            "strategic",
            [
                prof_dict(
                    "scenario",
                    [
                        prof_dict("operational", [100sp + 10scp + op for op ∈ 1:3])
                    for scp ∈ 1:2],
                )
            for sp ∈ 1:4],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            ScenarioProfile([
                OperationalProfile([111, 112, 113]),
                OperationalProfile([121, 122, 123]),
            ]),
            ScenarioProfile([
                OperationalProfile([211, 212, 213]),
                OperationalProfile([221, 222, 223]),
            ]),
            ScenarioProfile([
                OperationalProfile([311, 312, 313]),
                OperationalProfile([321, 322, 323]),
            ]),
            ScenarioProfile([
                OperationalProfile([411, 412, 413]),
                OperationalProfile([421, 422, 423]),
            ]),
        ])
        @test isa(
            tp_read,
            StrategicProfile{Int64,ScenarioProfile{Int64,OperationalProfile{Int64}}},
        )
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(
            tp_dict,
            StrategicProfile{Int64,ScenarioProfile{Int64,OperationalProfile{Int64}}},
        )
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # RepresentativeProfile{FixedProfile}
    function test_rp(ts)
        tp_read = time_profile("t_rp.csv", ts, dir_src)
        tp_dict = time_profile(prof_dict("representative", [1, 2]), ts, "")
        tp_hard = RepresentativeProfile([
            FixedProfile(1),
            FixedProfile(2),
        ])
        @test isa(tp_read, RepresentativeProfile{Int64,FixedProfile{Int64}})
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(tp_dict, RepresentativeProfile{Int64,FixedProfile{Int64}})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # RepresentativeProfile{OperationalProfile}
    function test_rpop(ts)
        tp_read = time_profile("t_rpop.csv", ts, dir_src)
        prof = prof_dict(
            "representative",
            [prof_dict("operational", [10rp + op for op ∈ 1:4]) for rp ∈ 1:2],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = RepresentativeProfile([
            OperationalProfile([11, 12, 13, 14]),
            OperationalProfile([21, 22, 23, 24]),
        ])
        @test isa(tp_read, RepresentativeProfile{Int64,OperationalProfile{Int64}})
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(tp_dict, RepresentativeProfile{Int64,OperationalProfile{Int64}})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # StrategicProfile{RepresentativeProfile{FixedProfile}}
    function test_sprp(ts)
        tp_read = time_profile("t_sprp.csv", ts, dir_src)
        prof = prof_dict(
            "strategic",
            [prof_dict("representative", [10sp + rp for rp ∈ 1:2]) for sp ∈ 1:4],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            RepresentativeProfile([FixedProfile(11), FixedProfile(12)]),
            RepresentativeProfile([FixedProfile(21), FixedProfile(22)]),
            RepresentativeProfile([FixedProfile(31), FixedProfile(32)]),
            RepresentativeProfile([FixedProfile(41), FixedProfile(42)]),
        ])
        @test isa(
            tp_read,
            StrategicProfile{Int64,RepresentativeProfile{Int64,FixedProfile{Int64}}},
        )
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(
            tp_dict,
            StrategicProfile{Int64,RepresentativeProfile{Int64,FixedProfile{Int64}}},
        )
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # StrategicProfile{RepresentativeProfile{FixedProfile}}
    function test_sprpop(ts)
        tp_read = time_profile("t_sprpop.csv", ts, dir_src)
        prof = prof_dict(
            "strategic",
            [
                prof_dict(
                    "representative",
                    [
                        prof_dict("operational", [100sp + 10rp + op for op ∈ 1:4])
                    for rp ∈ 1:2],
                )
            for sp ∈ 1:4],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            RepresentativeProfile([
                OperationalProfile([111, 112, 113, 114]),
                OperationalProfile([121, 122, 123, 124]),
            ]),
            RepresentativeProfile([
                OperationalProfile([211, 212, 213, 214]),
                OperationalProfile([221, 222, 223, 224]),
            ]),
            RepresentativeProfile([
                OperationalProfile([311, 312, 313, 314]),
                OperationalProfile([321, 322, 323, 324]),
            ]),
            RepresentativeProfile([
                OperationalProfile([411, 412, 413, 414]),
                OperationalProfile([421, 422, 423, 424]),
            ]),
        ])
        @test isa(
            tp_read,
            StrategicProfile{Int64,RepresentativeProfile{Int64,OperationalProfile{Int64}}},
        )
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(
            tp_dict,
            StrategicProfile{Int64,RepresentativeProfile{Int64,OperationalProfile{Int64}}},
        )
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # StrategicProfile{RepresentativeProfile{ScenarioProfile{FixedProfile}}}
    function test_sprpscp(ts)
        tp_read = time_profile("t_sprpscp.csv", ts, dir_src)
        prof = prof_dict(
            "strategic",
            [
                prof_dict(
                    "representative",
                    [
                        prof_dict("scenario", [100sp + 10rp + scp for scp ∈ 1:2])
                    for rp ∈ 1:2],
                )
            for sp ∈ 1:4],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            RepresentativeProfile([
                ScenarioProfile([FixedProfile(111), FixedProfile(112)]),
                ScenarioProfile([FixedProfile(121), FixedProfile(122)]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([FixedProfile(211), FixedProfile(212)]),
                ScenarioProfile([FixedProfile(221), FixedProfile(222)]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([FixedProfile(311), FixedProfile(312)]),
                ScenarioProfile([FixedProfile(321), FixedProfile(322)]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([FixedProfile(411), FixedProfile(412)]),
                ScenarioProfile([FixedProfile(421), FixedProfile(422)]),
            ]),
        ])
        @test isa(
            tp_read,
            StrategicProfile{
                Int64,
                RepresentativeProfile{Int64,ScenarioProfile{Int64,FixedProfile{Int64}}},
            },
        )
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(
            tp_dict,
            StrategicProfile{
                Int64,
                RepresentativeProfile{Int64,ScenarioProfile{Int64,FixedProfile{Int64}}},
            },
        )
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # StrategicProfile{RepresentativeProfile{ScenarioProfile{OperationalProfile}}}
    function test_sprpscpop(ts)
        tp_read = time_profile("t_sprpscpop.csv", ts, dir_src)
        prof = prof_dict(
            "strategic",
            [
                prof_dict(
                    "representative",
                    [
                        prof_dict(
                            "scenario",
                            [
                                prof_dict(
                                    "operational",
                                    [1000sp + 100rp + 10scp + op for op ∈ 1:4],
                                )
                            for scp ∈ 1:2],
                        )
                    for rp ∈ 1:2],
                )
            for sp ∈ 1:4],
        )
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            RepresentativeProfile([
                ScenarioProfile([
                    OperationalProfile([1111, 1112, 1113, 1114]),
                    OperationalProfile([1121, 1122, 1123, 1124]),
                ]),
                ScenarioProfile([
                    OperationalProfile([1211, 1212, 1213, 1214]),
                    OperationalProfile([1221, 1222, 1223, 1224]),
                ]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([
                    OperationalProfile([2111, 2112, 2113, 2114]),
                    OperationalProfile([2121, 2122, 2123, 2124]),
                ]),
                ScenarioProfile([
                    OperationalProfile([2211, 2212, 2213, 2214]),
                    OperationalProfile([2221, 2222, 2223, 2224]),
                ]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([
                    OperationalProfile([3111, 3112, 3113, 3114]),
                    OperationalProfile([3121, 3122, 3123, 3124]),
                ]),
                ScenarioProfile([
                    OperationalProfile([3211, 3212, 3213, 3214]),
                    OperationalProfile([3221, 3222, 3223, 3224]),
                ]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([
                    OperationalProfile([4111, 4112, 4113, 4114]),
                    OperationalProfile([4121, 4122, 4123, 4124]),
                ]),
                ScenarioProfile([
                    OperationalProfile([4211, 4212, 4213, 4214]),
                    OperationalProfile([4221, 4222, 4223, 4224]),
                ]),
            ]),
        ])
        @test isa(
            tp_read,
            StrategicProfile{
                Int64,
                RepresentativeProfile{
                    Int64,
                    ScenarioProfile{Int64,OperationalProfile{Int64}},
                },
            },
        )
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(
            tp_dict,
            StrategicProfile{
                Int64,
                RepresentativeProfile{
                    Int64,
                    ScenarioProfile{Int64,OperationalProfile{Int64}},
                },
            },
        )
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)
    end

    # Mixed time profile structure
    function test_mixed(ts)
        tp_read = time_profile("t_mixed.csv", ts, dir_src)
        prof = prof_dict("strategic", [
            prof_dict("representative", [
                prof_dict("scenario", [
                    1111,
                    prof_dict("operational", [1121, 1122, 1123, 1124]),
                ]),
                prof_dict("operational", [1211, 1212, 1213, 1214]),
            ]),
            prof_dict("scenario", [
                prof_dict("operational", [2111, 2112, 2113, 2114]),
                prof_dict("operational", [2121, 2122, 2123, 2124]),
            ]),
            [
                prof_dict("representative", [
                    prof_dict("scenario", [
                        prof_dict("operational", [1000sp + 100rp + 10scp + i for i ∈ 1:4])
                    for scp ∈ 1:2])
                for rp ∈ 1:2])
            for sp ∈ 3:4]...,
        ])
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            RepresentativeProfile([
                ScenarioProfile([
                    FixedProfile(1111),
                    OperationalProfile([1121, 1122, 1123, 1124]),
                ]),
                OperationalProfile([1211, 1212, 1213, 1214]),
            ]),
            ScenarioProfile([
                OperationalProfile([2111, 2112, 2113, 2114]),
                OperationalProfile([2121, 2122, 2123, 2124]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([
                    OperationalProfile([3111, 3112, 3113, 3114]),
                    OperationalProfile([3121, 3122, 3123, 3124]),
                ]),
                ScenarioProfile([
                    OperationalProfile([3211, 3212, 3213, 3214]),
                    OperationalProfile([3221, 3222, 3223, 3224]),
                ]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([
                    OperationalProfile([4111, 4112, 4113, 4114]),
                    OperationalProfile([4121, 4122, 4123, 4124]),
                ]),
                ScenarioProfile([
                    OperationalProfile([4211, 4212, 4213, 4214]),
                    OperationalProfile([4221, 4222, 4223, 4224]),
                ]),
            ]),
        ])
        @test isa(tp_read, StrategicProfile{Int64, TimeProfile{Int64}})
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(tp_dict, StrategicProfile{Int64, TimeProfile{Int64}})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)


        EMInp.profile_to_csv(tp_hard, "t_test.csv", ["#"])
        tp_write = time_profile("t_test.csv", ts, "")
        @test isa(tp_write, StrategicProfile{Int64, TimeProfile{Int64}})
        @test all(tp_read[t]== tp_write[t] for t ∈ ts)
        rm("t_test.csv")
    end

    # Partition time profile structure
    function test_part(ts)
        tp_read = time_profile("t_part.csv", ts, dir_src)
        prof = prof_dict("strategic", [
            prof_dict("representative", [
                prof_dict("scenario", [
                    1111,
                    prof_dict("partition", [1121, 1122]),
                ]),
                prof_dict("partition", [1211, 1212]),
            ]),
            prof_dict("scenario", [
                prof_dict("partition", [2111, 2112]),
                prof_dict("partition", [2121, 2122]),
            ]),
            [
                prof_dict("representative", [
                    prof_dict("scenario", [
                        prof_dict("partition", [1000sp + 100rp + 10scp + i for i ∈ 1:2])
                    for scp ∈ 1:2])
                for rp ∈ 1:2])
            for sp ∈ 3:4]...,
        ])
        tp_dict = time_profile(prof, ts, "")
        tp_hard = StrategicProfile([
            RepresentativeProfile([
                ScenarioProfile([
                    FixedProfile(1111),
                    PartitionProfile([1121, 1122]),
                ]),
                PartitionProfile([1211, 1212]),
            ]),
            ScenarioProfile([
                PartitionProfile([2111, 2112]),
                PartitionProfile([2121, 2122]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([
                    PartitionProfile([3111, 3112]),
                    PartitionProfile([3121, 3122]),
                ]),
                ScenarioProfile([
                    PartitionProfile([3211, 3212]),
                    PartitionProfile([3221, 3222]),
                ]),
            ]),
            RepresentativeProfile([
                ScenarioProfile([
                    PartitionProfile([4111, 4112]),
                    PartitionProfile([4121, 4122]),
                ]),
                ScenarioProfile([
                    PartitionProfile([4211, 4212]),
                    PartitionProfile([4221, 4222]),
                ]),
            ]),
        ])
        part_prof = StrategicProfile([
            RepresentativeProfile([ScenarioProfile([4,  2]), FixedProfile(2)]),
            FixedProfile(2),
            FixedProfile(2),
            FixedProfile(2),
        ])
        @test isa(tp_read, StrategicProfile{Int64, TimeProfile{Int64}})
        @test all(tp_read[t] == tp_hard[t] for t ∈ partition_duration(ts, part_prof))
        @test isa(tp_dict, StrategicProfile{Int64, TimeProfile{Int64}})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ partition_duration(ts, part_prof))

        EMInp.profile_to_csv(tp_hard, "t_test.csv", ["#"])
        tp_write = time_profile("t_test.csv", ts, "")
        @test isa(tp_write, StrategicProfile{Int64, TimeProfile{Int64}})
        @test all(tp_read[t]== tp_write[t] for t ∈ partition_duration(ts, part_prof))
        rm("t_test.csv")
    end

    # StrategicStochasticProfile{OperationalProfile}
    function test_tree(ts)
        tp_read = time_profile("t_strat_tree.csv", ts, dir_src)
        prof = prof_dict(
            "strategic_stochastic",
            [
                [prof_dict("operational", [100sp + 10br + op for op ∈ 1:4]) for br ∈ 1:n_br]
            for (sp, n_br) ∈ enumerate([1, 2, 4, 4])],
        )
        tp_dict = time_profile(prof, ts, "")
        op = OperationalProfile([11, 12, 13, 14])
        tp_hard = StrategicStochasticProfile([
            [op+100],
            [op+200, op+210],
            [op+300, op+310, op+320, op+330],
            [op+400, op+410, op+420, op+430],
        ])
        @test isa(tp_read, StrategicStochasticProfile{Int64, OperationalProfile{Int64}})
        @test all(tp_read[t] == tp_hard[t] for t ∈ ts)
        @test isa(tp_dict, StrategicStochasticProfile{Int64, OperationalProfile{Int64}})
        @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)

        EMInp.profile_to_csv(tp_hard, "t_test.csv", ["#"])
        tp_write = time_profile("t_test.csv", ts, "")
        @test isa(tp_write, StrategicStochasticProfile{Int64, OperationalProfile{Int64}})
        @test all(tp_write[t] == tp_hard[t] for t ∈ ts)
        rm("t_test.csv")
    end

    # SimpleTimes Structure
    ts = SimpleTimes(4, 1)
    test_op(ts)

    # TwoLevel structure with SimpleTimes
    ts = TwoLevel(4, 1, SimpleTimes(4, 1))
    test_op(ts)
    test_spop(ts)

    # OperationalScenarios and SimpleTimes
    ts = OperationalScenarios(2, SimpleTimes(4, 1))
    test_op(ts)
    test_scp(ts)
    test_scpop(ts)

    # TwoLevel structure with OperationalScenarios and SimpleTimes
    ts = TwoLevel(4, 1, OperationalScenarios(2, SimpleTimes(4, 1)))
    test_op(ts)
    test_scp(ts)
    test_scpop(ts)
    test_spop(ts)
    test_spscp(ts)
    test_spscpop(ts)

    # RepresentativePeriods and SimpleTimes
    ts = RepresentativePeriods(2, 8760, SimpleTimes(4, 1))
    test_op(ts)
    test_rp(ts)
    test_rpop(ts)

    # TwoLevel with RepresentativePeriods and SimpleTimes
    ts = TwoLevel(4, RepresentativePeriods(2, 8760, SimpleTimes(4, 1)))
    test_op(ts)
    test_rp(ts)
    test_rpop(ts)
    test_spop(ts)
    test_sprp(ts)
    test_sprpop(ts)

    # TwoLevel with RepresentativePeriods, OperationalScenarios, and SimpleTimes
    ts = TwoLevel(
        4,
        RepresentativePeriods(2, 8760, OperationalScenarios(2, SimpleTimes(4, 1))),
    )
    test_op(ts)
    test_rp(ts)
    test_rpop(ts)
    test_spop(ts)
    test_sprp(ts)
    test_sprpop(ts)
    test_sprpscp(ts)
    test_sprpscpop(ts)
    test_mixed(ts)
    test_part(ts)

    # TwoLevelTree structure with SimpleTimes
    ts = TwoLevelTree(1, [2, 2, 1], SimpleTimes(4, 1))
    test_op(ts)
    test_spop(ts)
    test_tree(ts)

    # Profile with numbers on different levels in the YAML syntax
    # - time_profile(x::AbstractDict, ts::TimeStructure, _::String)
    ts = TwoLevel(3, 1, RepresentativePeriods(2, 8760, SimpleTimes(3, 1)))
    prof = YAML.load("""
        type: strategic
        values:
          - {type: representative, values: [10, 12]}
          - 8
          - type: representative
            values:
              - {type: operational, values: [5, 6, 7]}
              - 9
        """)
    tp_dict = time_profile(prof, ts, "")
    tp_hard = StrategicProfile([
        RepresentativeProfile([FixedProfile(10), FixedProfile(12)]),
        FixedProfile(8),
        RepresentativeProfile([OperationalProfile([5, 6, 7]), FixedProfile(9)]),
    ])
    @test all(tp_dict[t] == tp_hard[t] for t ∈ ts)

    # Integer and float values result in a profile of floats
    # - EMInp._time_profile(T::Type{<:Union{OperationalProfile,PartitionProfile}}, vals::AbstractVector{<:Real}, ts::SimpleTimes)
    ts = SimpleTimes(2, 1)
    prof = YAML.load("{type: operational, values: [1, 2.5]}")
    @test isa(time_profile(prof, ts, ""), OperationalProfile{Float64})

    # Missing keys and invalid types result in an error
    # - EMInp._time_profile(x::AbstractDict, ts::TimeStructure)
    ts = TwoLevel(2, 1, SimpleTimes(4, 1))
    msg = "A profile requires the keys `type` and `values`."
    @test_throws ArgumentError(msg) time_profile(Dict("type" => "operational"), ts, "")
    @test_throws ArgumentError(msg) time_profile(Dict("values" => [1, 2]), ts, "")
    msg =
        "The profile type `operation` is not valid. The valid types are `operational`, " *
        "`partition`, `representative`, `scenario`, `strategic`, `strategic_stochastic`."
    @test_throws ArgumentError(msg) time_profile(prof_dict("operation", [1, 2]), ts, "")

    # A type missing in the time structure and a wrong order of nested profiles result in an
    # error
    # - EMInp._time_profile(T::Type{<:TimeProfile}, vals, ts::SimpleTimes)
    msg_order =
        " does not fit the time structure. Nested profiles must follow the order of the " *
        "time structure: `strategic` or `strategic_stochastic`, `representative`, " *
        "`scenario`, and `operational` or `partition`."
    msg = "The profile type `representative`" * msg_order
    prof = prof_dict("representative", [1, 2])
    @test_throws ArgumentError(msg) time_profile(prof, ts, "")
    ts = TwoLevel(2, 1, RepresentativePeriods(2, 8760, SimpleTimes(4, 1)))
    msg = "The profile type `strategic`" * msg_order
    prof = prof_dict("representative", [prof_dict("strategic", [1, 2]), 3])
    @test_throws ArgumentError(msg) time_profile(prof, ts, "")

    # Values of operational and partition profiles that are not numbers result in an error
    # - EMInp._time_profile(T::Type{<:Union{OperationalProfile,PartitionProfile}}, vals, ts::SimpleTimes)
    msg = "The `values` of a profile of type `operational` must be numbers."
    prof = prof_dict("operational", [1, prof_dict("operational", [2, 3])])
    @test_throws ArgumentError(msg) time_profile(prof, ts, "")

    # Entries of nested profiles that are neither numbers nor profiles result in an error
    # - EMInp._time_profile(x::Union{AbstractString,AbstractVector,Nothing}, ::TimeStructure)
    msg = "The entry `2` of a profile is neither a number nor a profile."
    @test_throws ArgumentError(msg) time_profile(prof_dict("strategic", [1, "2"]), ts, "")
    ts = TwoLevelTree(1, [2, 2, 1], SimpleTimes(4, 1))

    # Operational and partition profiles within one profile result in an error
    # - time_profile(x::AbstractDict, ts::TimeStructure, _::String)
    msg =
        "The profile `{type: strategic, ...}` contains both the types `operational` and " *
        "`partition`. Please use only one of them."
    prof = prof_dict(
        "strategic",
        [prof_dict("operational", [1, 2]), prof_dict("partition", [3, 4])],
    )
    @test_throws ArgumentError(msg) time_profile(prof, ts, "")

    # An array of arrays results in an error
    # - time_profile(x::Vector{<:Vector}, ts::TimeStructure, _::String)
    msg =
        "An array of arrays is not supported as profile. Please use a profile with the " *
        "keys `type` and `values` or a CSV file instead."
    @test_throws ArgumentError(msg) time_profile([[1, 2], [3, 4]], ts, "")

    # Several values without the column `op` or `part` result in an error
    # - EMInp._time_profile(df::DataFrame, ts::SimpleTimes)
    ts = TwoLevel(2, 1, SimpleTimes(4, 1))
    msg =
        "The CSV file `t_val.csv` has several values for the same operational time " *
        "structure, but neither the column `op` nor `part`. Please add one of the columns."
    @test_throws ArgumentError(msg) time_profile("t_val.csv", ts, dir_src)
end

@testset "Other utilities" begin
    # Resource matching test
    # - match_resource(p_id::AbstractString, 𝒫::Array{<:Resource})
    co2 = ResourceEmit("CO₂", 1.0)
    power = ResourceCarrier("Power", 0.0)
    water = ResourceCarrier("Water", 0.0)
    𝒫 = [co2, power, water]

    @test power == EMInp.match_resource("Power", 𝒫)
    msg =
        "The resource string `H₂` is used within a declaration, but not defined " *
        "in the file `resources.yml`. Please check that you do not have a typo."
    @test_throws msg EMInp.match_resource("H₂", 𝒫)

    # Node matching test
    # - match_node(p_id::AbstractString, 𝒩::Vector{<:EMB.Node})
    prof = FixedProfile(1)
    src = RefSource("src", prof, prof, prof, Dict(power => 1))
    snk = RefSink("snk", prof, Dict(:surplus => prof, :deficit => prof), Dict(power => 1))
    𝒩 = [src, snk]

    @test snk == EMInp.match_node("snk", 𝒩)
    msg =
        "The node string `solar_PV` is used within a declaration, but not defined " *
        "in the case file. Please check that you do not have a typo."
    @test_throws msg EMInp.match_node("solar_PV", 𝒩)

    # Exact ids are preferred over ids containing the node string
    penalty = Dict(:surplus => prof, :deficit => prof)
    snk_2 = RefSink("snk_2", prof, penalty, Dict(power => 1))
    𝒩 = [src, snk_2, snk]
    @test snk == EMInp.match_node("snk", 𝒩)
    @test snk_2 == EMInp.match_node("snk_2", 𝒩)

    # An exact id results in no warning, even if other node ids before contain it
    snk_3 = RefSink("snk_3", prof, penalty, Dict(power => 1))
    @test snk == (@test_logs EMInp.match_node("snk", [snk_2, snk_3, snk]))

    # Node ids with a prefix (e.g., an area) are matched exactly through the prefix
    snk_a = RefSink("a_snk", prof, penalty, Dict(power => 1))
    snk_a_2 = RefSink("a_snk_2", prof, penalty, Dict(power => 1))
    @test snk_a == (@test_logs EMInp.match_node("snk", [snk_a_2, snk_a]; prefix="a_"))
    @test snk_a_2 == EMInp.match_node("snk_2", [snk_a_2, snk_a]; prefix="a_")
    @test snk_a == EMInp.match_node("a_snk", [snk_a_2, snk_a]; prefix="a_")

    # A node string contained in a single id is matched without a warning
    @test src == (@test_logs EMInp.match_node("sr", 𝒩))

    # A node string contained in several ids results in a warning and the first node
    msg =
        "The node string `nk` is contained in the ids of several nodes (`snk_2`, `snk`). " *
        "The node `snk_2` is used. Please use the full node id."
    @test snk_2 == (@test_logs (:warn, msg) EMInp.match_node("nk", 𝒩))

    # Area matching test
    # - match_area(area_id::String, 𝒜::Vector{<:Area})
    av = GenAvailability("av_node", 𝒫)
    oslo = RefArea("OSL", "Oslo", 10.751, 59.921, av)
    trondheim = RefArea("TRD", "Trondheim", 10.398, 63.437, av)
    𝒜 = [oslo, trondheim]

    @test oslo == EMGExt.match_area("Oslo", 𝒜)
    @test oslo == EMGExt.match_area("OSL", 𝒜)
    msg =
        "The area string `Bergen` is used within a declaration for a transmission" *
        " corridor, but not defined in the case file. Please check that you do not" *
        " have a typo."
    @test_throws msg EMGExt.match_area("Bergen", 𝒜)

    # Mode matching test
    # - match_mode(mode_id::String, ℳ::Vector{<:TransmissionMode})
    pl = RefStatic("powerline", power, prof, prof, prof, prof, 2)
    pipe = PipeSimple("CO₂ pipe", co2, co2, power, prof, prof, prof, prof, prof)
    ℳ = [pl, pipe]

    @test pipe == EMGExt.match_mode("CO₂ pipe", ℳ)
    msg =
        "The mode string `H₂ pipe` is used within a declaration, but not defined" *
        " in the case file. Please check that you do not have a typo."
    @test_throws msg EMGExt.match_mode("H₂ pipe", ℳ)

    # Type mapping test
    # - map_type(type_map::Dict, data::Dict, field::String)
    # - map_type(type_map::Dict, key, field::String)
    @test RefSource == EMInp.map_type(EMInp.NODE_MAP, Dict("type" => "RefSource"), "type")
    @test Linear == EMInp.map_type(EMInp.LINK_MAP, "Linear", "formulation")
    msg_end =
        "is used within a declaration, but not registered. Please check that you do not " *
        "have a typo and that the package providing the type is loaded."
    msg = "The type string `RefSourc` of the field `type` " * msg_end
    node_data = Dict("type" => "RefSourc")
    @test_throws ArgumentError(msg) EMInp.map_type(EMInp.NODE_MAP, node_data, "type")
    msg = "The type string `Linar` of the field `formulation` " * msg_end
    link_data = Dict("formulation" => "Linar")
    @test_throws ArgumentError(msg) EMInp.map_type(EMInp.LINK_MAP, link_data, "formulation")
    msg = "The type string `Cyclic` of the field `storage_behavior` " * msg_end
    stor_data = Dict("storage_behavior" => "Cyclic")
    stor_map = EMInp.STORAGEBEHAVIOR_MAP
    @test_throws ArgumentError(msg) EMInp.map_type(stor_map, stor_data, "storage_behavior")

    # Extension mappings with a field name depending on the capacity
    EMIExt = Base.get_extension(EMInp, :EMIExt)
    inv_data = Dict("invest_charge_lifetime_mode" => "Studied")
    msg = "The type string `Studied` of the field `invest_charge_lifetime_mode` " * msg_end
    @test_throws ArgumentError(msg) EMIExt.get_lifetime_mode(inv_data, "charge")
    @test EMI.UnlimitedLife == EMIExt.get_lifetime_mode(Dict(), "charge")

    # Missing required investment fields result in an error
    # - EMIExt.get_field(element_data::Dict, field::String, str)
    msg = "The required field `invest_capacity_CAPEX` is missing in the investment data."
    @test_throws ArgumentError(msg) EMIExt.get_field(Dict(), "invest_capacity_CAPEX", nothing)
    field = "invest_capacity_max_installed"
    msg =
        "The required field `invest_level_max_installed` is missing in the investment " *
        "data."
    @test_throws ArgumentError(msg) EMIExt.get_field(Dict(), field, "level")

    # The fields of the investment mode and the lifetime are required
    # - EMIExt.get_inv_data(element_type, element_data::Dict, dir_data::String, 𝒯::TimeStructure; str=nothing)
    ts = TwoLevel(2, 1, SimpleTimes(4, 1))
    inv_data = Dict{String,Any}(
        "invest_capacity_CAPEX" => 10,
        "invest_capacity_max_installed" => 20,
        "invest_capacity_max_add" => 5,
    )
    msg = "The required field `invest_capacity_min_add` is missing in the investment data."
    @test_throws ArgumentError(msg) EMIExt.get_inv_data(RefSource, inv_data, "", ts)
    inv_data["invest_capacity_min_add"] = 0
    inv_data["invest_capacity_lifetime_mode"] = "Study"
    msg = "The required field `invest_capacity_lifetime` is missing in the investment data."
    @test_throws ArgumentError(msg) EMIExt.get_inv_data(RefSource, inv_data, "", ts)

    # Unsupported cost loss types result in a warning and the haversine distance
    mode_data = Dict("name" => "powerline", "cost_loss_type" => "rel", "distance" => 10)
    msg =
        "The field `cost_loss_type` of the transmission mode `powerline` has the " *
        "unsupported value `rel`. The haversine distance is hence used as distance factor."
    @test 500.0 == (@test_logs (:warn, msg) EMGExt.get_distance_factor(mode_data, 500.0))

    # The haversine distances are equal to the values of `Distances.haversine`
    bergen = RefArea("BGO", "Bergen", 5.334, 60.389, av)
    tromso = RefArea("TOS", "Tromsø", 18.955, 69.649, av)
    @test round(EMGExt.haversine(oslo, bergen); digits=4) == 304.2376
    @test round(EMGExt.haversine(oslo, trondheim); digits=4) == 391.5136
    @test round(EMGExt.haversine(bergen, trondheim); digits=4) == 430.1502
    @test round(EMGExt.haversine(oslo, tromso); digits=4) == 1147.3326
    @test EMGExt.haversine(oslo, bergen) ≈ EMGExt.haversine(bergen, oslo)
    @test EMGExt.haversine(oslo, oslo) == 0
    @test EMGExt.haversine(oslo, bergen; radius=1) ≈ 304.2376 / 6372.8 rtol=1e-6
end

@testset "Write utilities" begin
    dir_ts = mktempdir()
    misc = Dict(
        :profile_threshold => 3,
        :nested_field => ["src", "capacity"],
        :time_series_folder => dir_ts,
        :default_metadata => ["#metadata"],
    )

    # Strategic profiles of fixed profiles are written inline independent of their length
    # - EMInp.extract_values(profile::StrategicProfile{T,FixedProfile{T}}, ::Dict) where {T}
    @test EMInp.extract_values(StrategicProfile([1, 2, 3, 4]), misc) == [1, 2, 3, 4]

    # Profiles with at most two levels and arrays up to the threshold are written as
    # dictionaries, which are read as the same profile
    # - EMInp.extract_values(profile::TimeProfile, misc::Dict)
    # - EMInp.profile_to_dict(profile::T) where {T<:Union{OperationalProfile,PartitionProfile}}
    # - EMInp.profile_to_dict(profile::T) where {T<:Union{StrategicProfile,RepresentativeProfile,ScenarioProfile}}
    # - EMInp.profile_to_dict(profile::StrategicStochasticProfile)
    op_dict(vals) = OrderedDict("type" => "operational", "values" => vals)
    prof_cases = [
        (
            "Operational",
            OperationalProfile([1, 2]),
            op_dict([1, 2]),
            SimpleTimes(2, 1),
        ),
        (
            "Scenario",
            ScenarioProfile([1, 2]),
            OrderedDict("type" => "scenario", "values" => [1, 2]),
            OperationalScenarios(2, SimpleTimes(2, 1)),
        ),
        (
            "Strategic of operational",
            StrategicProfile([OperationalProfile([1, 2]), OperationalProfile([3, 4])]),
            OrderedDict("type" => "strategic", "values" => [op_dict([1, 2]), op_dict([3, 4])]),
            TwoLevel(2, 1, SimpleTimes(2, 1)),
        ),
        (
            "Strategic of representative",
            StrategicProfile([RepresentativeProfile([1, 2]), FixedProfile(3)]),
            OrderedDict(
                "type" => "strategic",
                "values" => [OrderedDict("type" => "representative", "values" => [1, 2]), 3],
            ),
            TwoLevel(2, 1, RepresentativePeriods(2, 8760, SimpleTimes(2, 1))),
        ),
        (
            "Representative of operational",
            RepresentativeProfile([OperationalProfile([1, 2]), OperationalProfile([3, 4])]),
            OrderedDict(
                "type" => "representative",
                "values" => [op_dict([1, 2]), op_dict([3, 4])],
            ),
            RepresentativePeriods(2, 8760, SimpleTimes(2, 1)),
        ),
        (
            "Strategic stochastic",
            StrategicStochasticProfile([
                [OperationalProfile([1, 2])],
                [OperationalProfile([3, 4]), OperationalProfile([5, 6])],
            ]),
            OrderedDict(
                "type" => "strategic_stochastic",
                "values" => [[op_dict([1, 2])], [op_dict([3, 4]), op_dict([5, 6])]],
            ),
            TwoLevelTree(1, [2], SimpleTimes(2, 1)),
        ),
    ]
    @testset "Dictionary - $(name)" for (name, prof, exp_dict, ts) ∈ prof_cases
        vals = EMInp.extract_values(prof, misc)
        @test vals == exp_dict
        @test all(time_profile(vals, ts, "")[t] == prof[t] for t ∈ ts)
    end
    prof = PartitionProfile([1, 3])
    exp_dict = OrderedDict("type" => "partition", "values" => [1, 3])
    @test EMInp.extract_values(prof, misc) == exp_dict

    # Profiles with more than two levels are written to a CSV file, even if they are short
    # - EMInp.extract_values(profile::TimeProfile, misc::Dict)
    # - EMInp.profile_depth(profile::Union{StrategicProfile,RepresentativeProfile,ScenarioProfile})
    ts = TwoLevel(2, 1, RepresentativePeriods(2, 8760, SimpleTimes(2, 1)))
    prof = StrategicProfile([
        RepresentativeProfile([OperationalProfile([1, 2]), FixedProfile(3)]),
        FixedProfile(4),
    ])
    path = EMInp.extract_values(prof, misc)
    @test path == joinpath(dir_ts, "src_capacity.csv")
    @test all(time_profile(path, ts, "")[t] == prof[t] for t ∈ ts)

    # Profiles with an array longer than the threshold on any level are written to CSV
    # - EMInp.extract_values(profile::TimeProfile, misc::Dict)
    # - EMInp.max_length(profile::Union{OperationalProfile,PartitionProfile})
    # - EMInp.max_length(profile::Union{StrategicProfile,RepresentativeProfile,ScenarioProfile})
    prof_cases = [
        ("Operational", OperationalProfile([1, 2, 3, 4]), SimpleTimes(4, 1)),
        (
            "Strategic",
            StrategicProfile([
                OperationalProfile([1, 2]),
                FixedProfile(3),
                FixedProfile(4),
                FixedProfile(5),
            ]),
            TwoLevel(4, 1, SimpleTimes(2, 1)),
        ),
        (
            "Representative",
            StrategicProfile([RepresentativeProfile([1, 2, 3, 4]), FixedProfile(5)]),
            TwoLevel(2, 1, RepresentativePeriods(4, 8760, SimpleTimes(2, 1))),
        ),
    ]
    @testset "CSV file - $(name)" for (name, prof, ts) ∈ prof_cases
        path = EMInp.extract_values(prof, misc)
        @test path == joinpath(dir_ts, "src_capacity.csv")
        @test all(time_profile(path, ts, "")[t] == prof[t] for t ∈ ts)
    end

    # Profiles are written to a CSV file independent of the threshold
    # - EMInp.profile_to_csv(profile::TimeProfile, misc::Dict)
    ts = TwoLevel(2, 1, SimpleTimes(2, 1))
    misc[:nested_field] = ["snk", "capacity"]
    prof = StrategicProfile([4, 5])
    path = EMInp.profile_to_csv(prof, misc)
    @test path == joinpath(dir_ts, "snk_capacity.csv")
    @test all(time_profile(path, ts, "")[t] == prof[t] for t ∈ ts)
    rm(dir_ts; recursive=true)

    # Anchors are only added to top-level keys equal to the id
    yaml_string = "axb:\n  a.b: 1\na.b:\n  x: 2\n"
    default_map = OrderedDict(Dict("id" => "a.b", "anchor" => "default_ab") => [])
    @test EMInp.add_anchor_to_yaml_string(yaml_string, default_map) ==
          "axb:\n  a.b: 1\na.b: &default_ab\n  x: 2\n"

    # Quoted merge keys of YAML 0.4.18 and later are turned back into merge keys
    @test EMInp.unquote_merge_keys(
        "a:\n  \"<<\": \"*default_a\"\n  b: \"x\"\n\"<<\": \"*default_c\"\n",
    ) == "a:\n  <<: *default_a\n  b: \"x\"\n<<: *default_c\n"
    @test EMInp.unquote_merge_keys("a:\n  <<: *default_a\n") == "a:\n  <<: *default_a\n"

    # Type strings of storage parameters are written without the module of the type
    # - EMInp.input_map(node::Storage)
    power = ResourceCarrier("Power", 0.0)
    stor = RefStorage{CyclicStrategic}(
        "stor",
        StorCapOpexVar(FixedProfile(10), FixedProfile(1)),
        StorCap(FixedProfile(100)),
        power,
        Dict(power => 1),
        Dict(power => 1),
    )
    stor_map = EMInp.input_map(stor)
    @test stor_map["charge_parameters_type"](stor) == :StorCapOpexVar
    @test stor_map["level_parameters_type"](stor) == :StorCap
end

@testset "Case data" begin
    # Case data for tests of extensions with the default values of the keyword arguments
    # - EMInp.CaseData(𝒯::TimeStructure, 𝒫::Vector{<:Resource}, modeltype::EnergyModel; kwargs...)
    𝒯 = TwoLevel(2, 1, SimpleTimes(4, 1))
    co2 = ResourceEmit("CO₂", 1.0)
    power = ResourceCarrier("Power", 0.0)
    𝒫 = [co2, power]
    modeltype = OperationalModel(Dict(co2 => FixedProfile(10)), Dict(co2 => FixedProfile(0)), co2)
    case_data = EMInp.CaseData(𝒯, 𝒫, modeltype)
    @test get_time_struct(case_data) == 𝒯
    @test get_products(case_data) == 𝒫
    @test EMInp.get_modeltype(case_data) == modeltype
    @test data_path(case_data) == ""
    @test EMInp.case(case_data) == BaseCase("case")
    @test EMInp.storyline(case_data) == BaseStoryline()
    @test isa(EMInp.case_desc(case_data), EMInp.ElementCaseDesc)
    @test isempty(EMInp.get_element_desc(EMInp.case_desc(case_data)))
    @test isempty(case_data.extra_case_data)

    # Case data with the keyword arguments
    case_data = EMInp.CaseData(
        𝒯,
        𝒫,
        modeltype;
        data_path="data",
        case=GeoBaseCase("case_geo"),
        storyline=Storyline("story"),
    )
    @test data_path(case_data) == "data"
    @test EMInp.case(case_data) == GeoBaseCase("case_geo")
    @test EMInp.storyline(case_data) == Storyline("story")
end

@testset "Emission data" begin
    𝒯 = TwoLevel(2, 1, SimpleTimes(4, 1))
    co2 = ResourceEmit("CO₂", 1.0)
    power = ResourceCarrier("Power", 0.0)
    𝒫 = [co2, power]
    modeltype = OperationalModel(Dict(co2 => FixedProfile(10)), Dict(co2 => FixedProfile(0)), co2)
    case_data = EMInp.CaseData(𝒯, 𝒫, modeltype)

    # An integer capture rate is read as `Float64` for a capture type with process emissions
    # - EMInp.create_emission_data(data_type::Type{<:CaptureData}, element_type, node_data::Dict, case_data::AbstractCaseData, modeltype::EnergyModel)
    node_data = Dict("emissions_process" => Dict("CO₂" => 2), "emissions_CO2_capture" => 1)
    data = EMInp.create_emission_data(
        CaptureProcessEmissions,
        RefNetworkNode,
        node_data,
        case_data,
        modeltype,
    )
    @test isa(data, CaptureProcessEmissions)
    @test co2_capture(data) == 1.0

    # An integer capture rate is read as `Float64` for `CaptureEnergyEmissions` with
    # process emissions
    # - EMInp.create_emission_data(data_type::Type{CaptureEnergyEmissions}, element_type, node_data::Dict, case_data::AbstractCaseData, modeltype::EnergyModel)
    data = EMInp.create_emission_data(
        CaptureEnergyEmissions,
        RefNetworkNode,
        node_data,
        case_data,
        modeltype,
    )
    @test isa(data, CaptureEnergyEmissions)
    @test co2_capture(data) == 1.0

    # An integer capture rate is read as `Float64` for `CaptureEnergyEmissions` without
    # process emissions
    # - EMInp.create_emission_data(data_type::Type{CaptureEnergyEmissions}, element_type, node_data::Dict, case_data::AbstractCaseData, modeltype::EnergyModel)
    node_data = Dict("emissions_CO2_capture" => 1)
    data = EMInp.create_emission_data(
        CaptureEnergyEmissions,
        RefNetworkNode,
        node_data,
        case_data,
        modeltype,
    )
    @test isa(data, CaptureEnergyEmissions)
    @test co2_capture(data) == 1.0
end
