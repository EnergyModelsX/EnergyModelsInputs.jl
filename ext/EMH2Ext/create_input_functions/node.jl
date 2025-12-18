"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::EMH2.AbstractElectrolyzer)
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::EMH2.AbstractReformer)

Add additional fields to the map for a given type compared to a `RefNetworkNode`.
"""
function EMInp.add_additional_fields!(
    map::OrderedDict{String,Any},
    ::EMH2.AbstractElectrolyzer,
)
    map["load_limits_type"] = x -> nameof(typeof(x.load_limits))
    map["minimum_load"] = EMH2.min_load
    map["maximum_load"] = EMH2.max_load
    map["stack_replacement_cost"] = EMH2.stack_replacement_cost
    map["degradation_rate"] = EMH2.degradation_rate
    map["stack_lifetime"] = EMH2.stack_lifetime
end
function EMInp.add_additional_fields!(
    map::OrderedDict{String,Any},
    node::EMH2.AbstractReformer,
)
    map["load_limits_type"] = x -> nameof(typeof(x.load_limits))
    map["minimum_load"] = EMH2.min_load
    map["maximum_load"] = EMH2.max_load
    map["commit_startup_OPEX"] = EMH2.opex_startup
    map["commit_startup_time"] = EMH2.time_startup
    map["commit_shutdown_OPEX"] = EMH2.opex_shutdown
    map["commit_shutdown_time"] = EMH2.time_shutdown
    map["commit_offline_OPEX"] = EMH2.opex_off
    map["commit_offline_time"] = EMH2.time_off
    map["ramp_parameter_type"] = x -> nameof(typeof(EMH2.ramp_limit(x)))
    EMInp.add_additional_fields!(map, EMH2.ramp_limit(node))
end

"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::EMH2.RampDown)
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::EMH2.RampUp)
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::EMH2.RampBi)

Add additional fields to the map for a `EMH2.AbstractRampParameters`.
"""
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::EMH2.RampDown)
    map["ramp_limit_down"] = EMH2.ramp_down
end
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::EMH2.RampUp)
    map["ramp_limit_up"] = EMH2.ramp_up
end
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::EMH2.RampBi)
    map["ramp_limit_down"] = EMH2.ramp_down
    map["ramp_limit_up"] = EMH2.ramp_up
end

"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, node::SimpleHydrogenStorage)

Add additional fields to the map for a `SimpleHydrogenStorage` compared to a `RefStorage`.
"""
function EMInp.add_additional_fields!(
    map::OrderedDict{String,Any},
    ::SimpleHydrogenStorage,
)
    map["level_to_charge"] = EMH2.level_charge
    map["discharge_to_charge"] = EMH2.discharge_charge
end

"""
    EMInp.input_map(node::HydrogenStorage)

Create a map of functions that can be used to generate the fields of a `node::HydrogenStorage`.
"""
function EMInp.input_map(node::HydrogenStorage)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "storage_behavior" =>
            x -> nameof(Base.unwrap_unionall(typeof(x)).parameters[1]),
    )
    if has_charge(node)
        map["charge_parameters_type"] = x -> typeof(charge(x))
        if EMB.has_charge_cap(node)
            map["charge_capacity"] = x -> capacity(charge(x))
        end
        if EMB.has_charge_OPEX_var(node)
            map["charge_OPEX_variable"] = x -> opex_var(charge(x))
        end
        if EMB.has_charge_OPEX_fixed(node)
            map["charge_OPEX_fixed"] = x -> opex_fixed(charge(x))
        end
    end
    if has_discharge(node)
        map["discharge_parameters_type"] = x -> typeof(discharge(x))
        if EMB.has_discharge_cap(node)
            map["discharge_capacity"] = x -> capacity(discharge(x))
        end
        if EMB.has_discharge_OPEX_var(node)
            map["discharge_OPEX_variable"] = x -> opex_var(discharge(x))
        end
        if EMB.has_discharge_OPEX_fixed(node)
            map["discharge_OPEX_fixed"] = x -> opex_fixed(discharge(x))
        end
    end
    map["level_parameters_type"] = x -> typeof(level(x))
    map["level_capacity"] = x -> capacity(level(x))
    if EMB.has_level_OPEX_var(node)
        map["level_OPEX_variable"] = x -> opex_var(level(x))
    end
    if EMB.has_level_OPEX_fixed(node)
        map["level_OPEX_fixed"] = x -> opex_fixed(level(x))
    end
    map["resource_stored"] = storage_resource

    map["level_to_charge"] = EMH2.level_charge
    map["discharge_to_charge"] = EMH2.discharge_charge
    map["resource_electricity"] = EMH2.electricity_resource
    map["pressure_minimum"] = EMH2.p_min
    map["pressure_charge"] = EMH2.p_charge
    map["pressure_maximum"] = EMH2.p_max

    return map
end
