"""
    EMInp.input_map(node::HydroReservoir)
    EMInp.input_map(node::HydroGate)
    EMInp.input_map(node::HydroUnit)

Create a map of functions that can be used to generate the fields of a `HydroReservoir`,
`HydroGate` or a `HydroUnit`.
"""
function EMInp.input_map(node::HydroReservoir)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "storage_behavior" => x -> Base.unwrap_unionall(typeof(x)).parameters[1],
    )
    if EMB.has_level_OPEX_var(node)
        map["level_OPEX_variable"] = x -> opex_var(level(x))
    end
    if EMB.has_level_OPEX_fixed(node)
        map["level_OPEX_fixed"] = x -> opex_fixed(level(x))
    end
    map["level_parameters_type"] = x -> typeof(x.vol)
    map["level_capacity"] = x -> capacity(x.vol)
    map["level_inflow"] = EMRP.vol_inflow
    map["resource_stored"] = x -> storage_resource(x)
    return map
end
function EMInp.input_map(node::HydroGate)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
    )
    EMInp.add_capacity_field!(map, node)
    EMInp.add_opex_fields!(map, node)
    map["resource_water"] = x -> x.resource
    return map
end
function EMInp.input_map(node::EMRP.HydroUnit)
    map = OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
    )
    EMInp.add_capacity_field!(map, node)
    EMInp.add_opex_fields!(map, node)
    map["resource_electricity"] = EMRP.electricity_resource
    map["resource_water"] = EMRP.water_resource
    map["pq_type"] = x -> typeof(EMRP.pq_curve(x))
    map["pq_power_level"] = x -> EMRP.power_level(EMRP.pq_curve(x))
    map["pq_discharge_level"] = x -> EMRP.discharge_level(EMRP.pq_curve(x))
    return map
end

"""
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, node::AbstractNonDisRES)
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, node::HydroStorage)
    EMInp.add_additional_fields!(map::OrderedDict{String,Any}, node::AbstractBattery)

Add additional fields to the map for an `AbstractNonDisRES`, `HydroStorage` or `AbstractBattery`.
"""
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::AbstractNonDisRES)
    map["profile"] = EMRP.profile
end
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::HydroStorage)
    map["level_initial"] = EMRP.level_init
    map["level_inflow"] = EMRP.level_inflow
    map["level_min"] = EMRP.level_min
end
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, node::AbstractBattery)
    map["battery_life_type"] = x -> typeof(EMRP.battery_life(x))
    if EMRP.has_degradation(node)
        map["battery_life_degradation"] = EMRP.degradation
    end
    if isa(EMRP.battery_life(node), CycleLife)
        map["battery_life_cycles"] = EMRP.cycles
        map["battery_life_stack_cost"] = EMRP.stack_cost
    end
    if isa(node, ReserveBattery)
        map["reserve_up"] = EMRP.reserve_up
        map["reserve_down"] = EMRP.reserve_down
    end
end
