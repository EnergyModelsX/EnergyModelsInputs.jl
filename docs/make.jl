using Documenter
using DocumenterInterLinks
using EnergyModelsInputs
using TimeStruct

# Copy the NEWS.md file
news = "docs/src/manual/NEWS.md"
if isfile(news)
    rm(news)
end
cp("NEWS.md", news)

links = InterLinks(
    "TimeStruct" => "https://sintefore.github.io/TimeStruct.jl/stable/",
    "EnergyModelsBase" => "https://energymodelsx.github.io/EnergyModelsBase.jl/stable/",
    "EnergyModelsGeography" => "https://energymodelsx.github.io/EnergyModelsGeography.jl/stable/",
    "EnergyModelsHeat" => "https://energymodelsx.github.io/EnergyModelsHeat.jl/stable/",
    "EnergyModelsHydrogen" => "https://energymodelsx.github.io/EnergyModelsHydrogen.jl/stable/",
    "EnergyModelsInvestments" => "https://energymodelsx.github.io/EnergyModelsInvestments.jl/stable/",
    "EnergyModelsRenewableProducers" => "https://energymodelsx.github.io/EnergyModelsRenewableProducers.jl/stable/",
    "EnergyModelsCO2" => "https://energymodelsx.github.io/EnergyModelsCO2.jl/stable/",
)

DocMeta.setdocmeta!(
    EnergyModelsInputs,
    :DocTestSetup,
    :(using EnergyModelsInputs);
    recursive = true,
)

makedocs(
    sitename = "EnergyModelsInputs",
    format = Documenter.HTML(;
        prettyurls = get(ENV, "CI", "false") == "true",
        edit_link = "main",
        assets = String[],
        canonical = "https://clean_export.pages.sintef.no/energymodelsinputs.jl/",
    ),
    modules = [EnergyModelsInputs],
    pages = [
        "Home" => "index.md",
        "Manual" => Any[
            "Quick Start"=>"manual/quick-start.md",
            "Philosophy"=>"manual/philosophy.md",
            "File format"=>"manual/file_format.md",
            "File fields"=>"manual/file_field_info.md",
            "Example"=>"manual/simple-example.md",
            "Release notes"=>"manual/NEWS.md",
        ],
        "Extensions" => Any[
            "Information"=>"extensions/general.md",
            "RenewableProducers"=>"extensions/emrp.md",
            "CO₂"=>"extensions/emco2.md",
            "Hydrogen"=>"extensions/emh2.md",
            "Heat"=>"extensions/emheat.md",
        ],
        "Library" => Any[
            "Public"=>"library/public.md",
            "Internals"=>Any[
                "Reference"=>"library/internals/reference.md",
            ],
        ],
    ],
    plugins = [links],
    repo = "https://gitlab.sintef.no/clean_export/energymodelsinputs.jl/blob/{commit}{path}#{line}",
)

# deploydocs(;
#     repo = "github.com/EnergyModelsX/EnergyModelsInputs.jl.git",
# )
