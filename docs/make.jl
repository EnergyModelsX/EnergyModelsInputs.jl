using Documenter
using DocumenterInterLinks
using CleanExport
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
    "EnergyModelsInvestments" => "https://energymodelsx.github.io/EnergyModelsInvestments.jl/stable/",
)

DocMeta.setdocmeta!(CleanExport, :DocTestSetup, :(using CleanExport); recursive=true)

makedocs(
    sitename = "EnergyModelsInputs",
    format = Documenter.HTML(;
        prettyurls=get(ENV, "CI", "false") == "true",
        edit_link="main",
        assets=String[],
        canonical="https://clean_export.pages.sintef.no/cleanexport.jl/",
    ),
    modules = [CleanExport],
    pages = [
        "Home" => "index.md",
        "Manual" => Any[
            "Quick Start" => "manual/quick-start.md",
            "Philosophy" => "manual/philosophy.md",
            "File format" => "manual/file_format.md",
            "Example" => "manual/simple-example.md",
            "Release notes" => "manual/NEWS.md",
        ],
        "Library" => Any[
            "Public" => "library/public.md",
            "Internals" => Any[
                "Reference" => "library/internals/reference.md",
            ]
        ]
    ],
    plugins=[links],
    repo="https://gitlab.sintef.no/clean_export/cleanexport.jl/blob/{commit}{path}#{line}"
)

# deploydocs(;
#     repo = "github.com/EnergyModelsX/EnergyModelsInputs.jl.git",
# )
