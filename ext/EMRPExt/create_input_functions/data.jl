"""
    INP.input_map(data::ScheduleConstraint)

Create a map of functions that can be used to generate the fields of a `ScheduleConstraint`.
"""
function INP.input_map(::ScheduleConstraint)
    map = OrderedDict{String,Any}()
    map["schedule_type"] = x -> Base.unwrap_unionall(typeof(x)).parameters[1]
    map["schedule_resource"] = EMRP.resource
    map["schedule_value"] = x -> x.value
    map["schedule_flag"] = x -> x.flag
    map["schedule_penalty"] = x -> x.penalty
    return map
end
