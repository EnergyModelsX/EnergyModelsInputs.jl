# [Create input files from case](@id how_to-create_inp_files)

## [Basic input file creation](@id how_to-create_inp_files-basic)

If you already have an EMX `case`, either as [`Case`](@extref EnergyModelsBase.Case) or with the former dictionary structure, you can generate the input files used in this package automatically.
This requires at least an EMX case of version 0.9.

```julia
create_input_files(case, model, folder)
```

!!! danger "Custom elements"
    If your `case` includes custom `Node`s, `Link`s, `Resource`s, etc, you need to extend `EnergyModelsInputs` with corresponding functionality.
    See the *[customized elements](@ref how_to-create_inp_files-custom)* section below for more details on how to do this.

    Only nodes and links, and areas and transmission corridors with `EnergyModelsGeography`, are written.
    Other elements, *e.g.*, future values, are not written and result in a warning.

Some optional keyword arguments can be adjusted.
By default, the function writes profiles with at most two levels as *[profile dictionaries](@ref man-format-dict)* if none of their arrays has more than 10 elements.
Other profiles are written to .csv-files, while a `StrategicProfile` of `FixedProfile`s is always written as array.
The threshold can be adjusted to, say, 20, as follows:

```julia
create_input_files(case, model, folder; profile_threshold = 20)
```

The optional argument `casename = "case_base"` can be used to set the name of the main case `.yml`-file.

A final optional parameter is the `default_map`.
This parameter can be used to create default technologies in the `techs.yml` file.
This mapping provides the function anchors to make references in the case file to this `techs.yml`-file.
The functionality only stores values in the case file that are different from the default values in the `techs.yml` file.
For an example of this functionality, see the file `test/test_EMB_base.jl`.

!!! danger "using EnergyModelsGeography"
    When creating input files using `EnergyModelsGeography` one must be aware that for `TransmissionMode`s `cost_loss_type` is always set to `absolute` (default) as this cannot be inferred from the model.
    For this reason, you must manually fix potential costs and losses after file creation for each of the `TransmissionModes`, if desired.

    Also note that even though the `regions.yml` file is created, its coupling to the case file must currently be done manually.

!!! danger "Using EnergyModelsRecedingHorizon"
    Writing input files is not implemented for a `RecHorOperationalModel` and results in an error.

## [Customized elements](@id how_to-create_inp_files-custom)

If you have a custom `Node` that uses the same fields as `RefSource`, `RefNetworkNode` or `RefSink` and being a subtype of `Source`, `NetworkNode` or `Sink`, respectively, no changes are needed.
If you have an extra field on top of these you can add such a field with

```julia
using TimeStruct
using EnergyModelsBase
using EnergyModelsInputs
const EMInp = EnergyModelsInputs
struct LimitedFlexibleInput <: NetworkNode
    id::Any
    cap::TimeProfile
    opex_var::TimeProfile
    opex_fixed::TimeProfile
    limit::Dict{<:Resource,<:Real}
    input::Dict{<:Resource,<:Real}
    output::Dict{<:Resource,<:Real}
    data::Vector{<:Data}
end
function EMInp.add_additional_fields!(map::OrderedDict{String,Any}, ::LimitedFlexibleInput)
    map["limit"] = x -> x.limit
end
```

Here, the other fields (*e.g.*, `cap` and `opex_var`) are added for `LimitedFlexibleInput` through being a subtype of `Node` (which has the fields from `RefNetworkNode` implemented by default).
A similar exercise must be done for `Link`s, `Area`s, `TransmissionMode`s, `Transmission`, `Resource`s, etc.

If some fields must be removed or the user wants full flexibility (*e.g.*, changing the names), one can create the functionality for the full node as follows

```julia
function EMInp.input_map(node::LimitedFlexibleInput)
    return OrderedDict{String,Any}(
        "type" => x -> nameof(typeof(x)),
        "capacity_limited" => capacity,
        "opex_var" => opex_var,
        "opex_fixed" => opex_fixed,
        "limit" => x -> x.limit,
    )
end
```

The functions above are utilized for translating a [`Case`](@extref EnergyModelsBase.Case) type or the old dictionary format to the input file format.
You **must** also create the corresponding translation from the input file format to a [`Case`](@extref EnergyModelsBase.Case) type through providing a new method to the function [`create_single_node`](@ref EnergyModelsInputs.create_single_node):

```julia
function EMInp.create_single_node(
    node_type::Type{LimitedFlexibleInput},
    id,
    node_data::Dict,
    case_data::AbstractCaseData,
    storyline::AbstractStoryline,
    modeltype::EnergyModel,
)
    # Extract the time structure and the resources
    𝒯 = get_time_struct(case_data)
    𝒫 = get_products(case_data)
    dir_data = data_path(case_data)

    # Create the node
    return node_type(
        id,
        time_profile(node_data["capacity"], 𝒯, dir_data),
        time_profile(node_data["OPEX_variable"], 𝒯, dir_data),
        time_profile(node_data["OPEX_fixed"], 𝒯, dir_data),
        resource_dict(Dict(node_data["limit"]), 𝒫),
        resource_dict(Dict(node_data["input"]), 𝒫),
        resource_dict(Dict(node_data["output"]), 𝒫),
        EMInp.create_data(node_type, node_data, case_data, modeltype),
    )
end
```

In addition, you **must** add the type mapping to the global dictionary `NODE_MAP`, *e.g.*, as  `EMInp.NODE_MAP["LimitedFlexibleInput"] = LimitedFlexibleInput`.

For a full example in extending `EnergyModelsInputs` to your package, see the extensions `EMInpExt` of the packages listed in *[Packages with an extension](@ref ext-gen-pkgs)*.

## [Motivation for the functionality](@id how_to-create_inp_files-motivation)

Several motivational reasons triggered the development of this functionality:

- Users new to the package can have a simple way of transferring their existing (and potentially large) case to the suggested input files and start editing these instead.
- The functionality also provide users a simple way to test if the setup works for their case without having to spend much time on manually creating input files that they potentially would not use in the end.
  This point is important to motivate users to start using this package.
- It enables users to get familiar with the package through a case they are already familiar with in a simple fashion.
- Users that want to continue with the flexibility of setting up the case using coding (a flexibility that could practically never be achieved with input files) could use the structure and functionality of the package, and convert the case for other users that rather would like to have it in the input file structure provided by this package.
- The functionality provides the developer a simple way of standardizing the input files (with proper format) and also enables better control of the example files in the package.
  One could for example autogenerate commented descriptions for each field based on a standardized map.
