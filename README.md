# EnergyModelsInputs

[![DOI](https://joss.theoj.org/papers/10.21105/joss.06619/status.svg)](https://doi.org/10.21105/joss.06619)
[![Build Status](https://github.com/EnergyModelsX/EnergyModelsInputs.jl/workflows/CI/badge.svg)](https://github.com/EnergyModelsX/EnergyModelsInputs.jl/actions?query=workflow%3ACI)
[![Stable](https://img.shields.io/badge/docs-stable-4495d1.svg)](https://energymodelsx.github.io/EnergyModelsInputs.jl/stable/)
[![In Development](https://img.shields.io/badge/docs-dev-4495d1.svg)](https://energymodelsx.github.io/EnergyModelsInputs.jl/dev/)

This package is designed to simplify the creation of energy system models using the `EnergyModelsX` framework by allowing to build models from files (YAML, CSV).
It natively supports structures defined in `EnergyModelsBase`, `EnergyModelsGeography` and `EnergyModelsInvestments` and can be easily extended to support additional packages by defining an extension in these packages.

> [!IMPORTANT]
> At the current stage, all extensions for the individual packages are still located within `EnergyModelsInputs`, as the packages could not have extensions for an unregistered package.
> This will change once the package `EnergyModelsInputs` is registered, as we will then move the extensions to the respective packages.
>
> At that point, we will also release a new breaking version in which the connections may change.

## Usage

The usage of the package is best illustrated through the commented [`examples`](examples).
The examples are minimum working examples highlighting how to build simple energy system models and how the workflow with input files differs from creating the models directly in Julia code.

## Cite

If you find `EnergyModelsInputs` useful in your work, we kindly request that you cite the following *[publication](https://doi.org/10.21105/joss.06619)*:

```bibtex
@article{hellemo2024energymodelsx,
  title = {EnergyModelsX: Flexible Energy Systems Modelling with Multiple Dispatch},
  author = {Hellemo, Lars and B{\o}dal, Espen Flo and Holm, Sigmund Eggen and Pinel, Dimitri and Straus, Julian},
  journal = {Journal of Open Source Software},
  volume = {9},
  number = {97},
  pages = {6619},
  year = {2024},
  doi = {https://doi.org/10.21105/joss.06619},
}
```

For earlier work, see our *[paper in Applied Energy](https://www.sciencedirect.com/science/article/pii/S0306261923018482)*:

```bibtex
@article{boedal_2024,
  title = {Hydrogen for harvesting the potential of offshore wind: A {N}orth {S}ea case study},
  journal = {Applied Energy},
  volume = {357},
  pages = {122484},
  year = {2024},
  issn = {0306-2619},
  doi = {https://doi.org/10.1016/j.apenergy.2023.122484},
  url = {https://www.sciencedirect.com/science/article/pii/S0306261923018482},
  author = {Espen Flo B{\o}dal and Sigmund Eggen Holm and Avinash Subramanian and Goran Durakovic and Dimitri Pinel and Lars Hellemo and Miguel Mu{\~n}oz Ortiz and Brage Rugstad Knudsen and Julian Straus}
}
```

## Project Funding

The initial development of `EnergyModelsInputs` was funded by the Norwegian Research Council in the project *[Clean Export](https://www.sintef.no/en/projects/2020/cleanexport/)*, project number [308811](https://prosjektbanken.forskningsradet.no/project/FORISS/308811).
Subsequent development was financed through the project *[ZEESA](https://www.sintef.no/en/projects/2023/zeesa-zero-emission-energy-systems-for-the-arctic/)*, project number [336342](https://prosjektbanken.forskningsradet.no/project/FORISS/336342), and through the European Union’s Horizon Europe research and innovation programme in the projects *[iDesignRES](https://idesignres.eu/)* under grant agreement [101095849](https://doi.org/10.3030/101095849) and *[Flex4Fact](https://flex4fact.eu/home-3/)* under grant agreement [101058657](https://doi.org/10.3030/101058657).
