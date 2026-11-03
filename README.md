# EnergyModelsInputs

[![Pipeline: passing](https://gitlab.sintef.no/clean_export/energymodelsinputs.jl/badges/main/pipeline.svg)](https://gitlab.sintef.no/clean_export/energymodelsinputs.jl/-/jobs)
[![Code Style: Blue](https://img.shields.io/badge/code%20style-blue-4495d1.svg)](https://github.com/invenia/BlueStyle)
[![Docs: stable](https://img.shields.io/badge/docs-stable-4495d1.svg)](https://clean_export.pages.sintef.no/energymodelsinputs.jl)

This package is designed to simplify the creation of energy system models using the `EnergyModelsX` framework by allowing to build models from files (YAML, CSV).
It natively supports structures defined in `EnergyModelsBase`, `EnergyModelsGeography` and `EnergyModelsInvestments` and can be easily extended to support additional packages by defining an extension in these packages.

## Usage

The package is used by loading the package and calling the function `setup_case_model`.
Refer to the *[quick start section](https://clean_export.pages.sintef.no/energymodelsinputs.jl/manual/quick-start/)* for more information.
Note that you have to load all packages of `EnergyModelsX` you want to use.
Otherwise, the extensions for the individual packages will not load.

## Funding

This package was funded by the Norwegian Research Council in the project Clean Export, project number [308811](https://prosjektbanken.forskningsradet.no/project/FORISS/308811)
