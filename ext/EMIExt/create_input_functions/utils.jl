"""
    create_global_data_file(model::InvestmentModel, folder_default::String, misc::Dict)

Creates a global data file, `global_data.yml`, for the given `model` in the specified `folder_default`.
The `misc` dictionary contains additional information for creating csv-files if needed.
"""
function INP.create_global_data_file(
    model::InvestmentModel,
    folder_default::String,
    misc::Dict,
)
    filename = joinpath(folder_default, "global_data.yml")
    model_dict = OrderedDict(
        "emission_limit" => INP.extract_values(emission_limit(model), misc),
        "emission_price" => INP.extract_values(emission_price(model), misc),
        "discount_rate" => INP.extract_values(discount_rate(model), misc),
    )
    @info "Writing $filename"
    YAML.write_file(filename, model_dict)
end
