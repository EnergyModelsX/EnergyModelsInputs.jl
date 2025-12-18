"""
    create_global_data_file(modeltype::InvestmentModel, folder_default::String, misc::Dict)

Creates a global data file, `global_data.yml`, for the given `modeltype` in the specified
`folder_default`. The `misc` dictionary contains additional information for creating
csv-files if needed.
"""
function EMInp.create_global_data_file(
    modeltype::InvestmentModel,
    folder_default::String,
    misc::Dict,
)
    filename = joinpath(folder_default, "global_data.yml")
    model_dict = OrderedDict(
        "emission_limit" => EMInp.extract_values(emission_limit(modeltype), misc),
        "emission_price" => EMInp.extract_values(emission_price(modeltype), misc),
        "discount_rate" => EMInp.extract_values(discount_rate(modeltype), misc),
        "co2_instance" => co2_instance(modeltype),
    )
    @info "Writing $filename"
    YAML.write_file(filename, model_dict)
end
