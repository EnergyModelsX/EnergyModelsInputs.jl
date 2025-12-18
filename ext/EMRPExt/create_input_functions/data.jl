"""
    EMInp.input_map(data::ScheduleConstraint{EqualSchedule})
    EMInp.input_map(data::ScheduleConstraint{MaxSchedule})
    EMInp.input_map(data::ScheduleConstraint{MinSchedule})

Create a map of functions that can be used to generate the fields of a `ScheduleConstraint`.
"""
function EMInp.input_map(::ScheduleConstraint{EqualSchedule})
    map = OrderedDict{String,Any}()
    map["schedule_equal_resource"] = EMRP.resource
    map["schedule_equal_value"] = x -> x.value
    map["schedule_equal_flag"] = x -> x.flag
    map["schedule_equal_penalty"] = x -> x.penalty
    return map
end
function EMInp.input_map(::ScheduleConstraint{MaxSchedule})
    map = OrderedDict{String,Any}()
    map["schedule_maximum_resource"] = EMRP.resource
    map["schedule_maximum_value"] = x -> x.value
    map["schedule_maximum_flag"] = x -> x.flag
    map["schedule_maximum_penalty"] = x -> x.penalty
    return map
end
function EMInp.input_map(::ScheduleConstraint{MinSchedule})
    map = OrderedDict{String,Any}()
    map["schedule_minimum_resource"] = EMRP.resource
    map["schedule_minimum_value"] = x -> x.value
    map["schedule_minimum_flag"] = x -> x.flag
    map["schedule_minimum_penalty"] = x -> x.penalty
    return map
end
