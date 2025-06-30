"""
    process_emissions_dict(data::EmissionsData)

Get the emissions from an `EmissionsData` object.
"""
process_emissions_dict(data::EmissionsData) = data.emissions

"""
    input_map(data::EmissionsData)

Create a map of functions that can be used to generate the fields of an `EmissionsData`.
"""
function input_map(data::EmissionsData)
    map = OrderedDict{String,Any}()
    map["emissions_type"] = x -> nameof(typeof(x))
    if :emissions ∈ fieldnames(typeof(data)) && ~isempty(process_emissions_dict(data))
        map["emissions_process"] = process_emissions_dict
    end
    if :co2_capture ∈ fieldnames(typeof(data))
        map["emissions_CO2_capture"] = co2_capture
    end
    return map
end
