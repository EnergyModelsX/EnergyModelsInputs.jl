using Documenter
using DocumenterInterLinks
using EnergyModelsBase
using EnergyModelsGeography
using EnergyModelsInputs
using EnergyModelsInvestments
using EnergyModelsRecedingHorizon
using TimeStruct

const EMB = EnergyModelsBase
const EMG = EnergyModelsGeography
const EMI = EnergyModelsInvestments
const EMRH = EnergyModelsRecedingHorizon

const EMInp = EnergyModelsInputs

const EMGExt = Base.get_extension(EnergyModelsInputs, :EMGExt)
const EMRHExt = Base.get_extension(EnergyModelsInputs, :EMRHExt)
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
    "EnergyModelsRecedingHorizon" => "https://energymodelsx.github.io/EnergyModelsRecedingHorizon.jl/stable/",
    "EnergyModelsCO2" => "https://energymodelsx.github.io/EnergyModelsCO2.jl/stable/",
)

DocMeta.setdocmeta!(
    EnergyModelsInputs,
    :DocTestSetup,
    :(using EnergyModelsInputs);
    recursive=true,
)

makedocs(
    sitename="EnergyModelsInputs",
    format=Documenter.HTML(;
        prettyurls=get(ENV, "CI", "false") == "true",
        edit_link="main",
        assets=["assets/custom.css"],
        collapselevel=1,
        ansicolor = true,
    ),
    modules=[
        EnergyModelsInputs,
        Base.get_extension(EnergyModelsInputs, :EMGExt),
        Base.get_extension(EnergyModelsInputs, :EMIExt),
        Base.get_extension(EnergyModelsInputs, :EMRHExt),
    ],
    pages=[
        "Home" => "index.md",
        "Manual" => Any[
            "Quick Start"=>"manual/quick-start.md",
            "Philosophy"=>"manual/philosophy.md",
            "File format"=>"manual/file_format.md",
            "Example"=>"manual/simple-example.md",
            "Release notes"=>"manual/NEWS.md",
        ],
        "Field reference" => Any[
            "Introduction"=>"fields/introduction.md",
            "Base"=>"fields/emb.md",
            "Geography"=>"fields/emg.md",
            "Investments"=>"fields/emi.md",
            "RecedingHorizon"=>"fields/emrh.md",
        ],
        "Extensions" => Any[
            "Information"=>"extensions/general.md",
            "RenewableProducers"=>"extensions/emrp.md",
            "CO₂"=>"extensions/emco2.md",
            "Hydrogen"=>"extensions/emh2.md",
            "Heat"=>"extensions/emheat.md",
        ],
        "How to" => Any[
            "Create input files"=>"how-to/create-input-files-from-case.md",
            "Add element collections"=>"how-to/add-element-collection.md",
            "Update models"=>"how-to/update-models.md",
        ],
        "Library" => Any[
            "Public"=>"library/public.md",
            "Internals"=>Any[
                "library/internals/types.md",
                "library/internals/functions-read.md",
                "library/internals/functions-elem_desc.md",
                "library/internals/functions-write.md",
                "library/internals/methods-fields.md",
                "library/internals/methods-EMB.md",
                "library/internals/methods-EMGExt.md",
                "library/internals/methods-EMIExt.md",
                "library/internals/methods-EMRHExt.md",
            ],
        ],
    ],
    plugins=[links],
    repo="https://github.com/EnergyModelsX/EnergyModelsInputs.jl/blob/{commit}{path}#{line}",
)

deploydocs(;
    repo = "github.com/EnergyModelsX/EnergyModelsInputs.jl.git",
)
