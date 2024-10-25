# [Philosophy](@id man-phil)

## [General design philosophy](@id man-phil-gen)

The main goal of `EnergyModelsInputs` is to simplify the creation of a model using the `EnergyModelsX` framework by reducing to a minimum the need for coding.
This approach allows users to focus on their analysis rather than the intricacies of coding, making the process more accessible and efficient.

## [Key Features](@id man-phil-features)

- Ease of Use: Create models using simple YAML files.
- Flexibility: Reference timeseries in CSV files.
- Modularity: Use predefined templates for common elements to streamline the process of creating model instances.
- Extensibility: Integrate with other packages like `EnergyModelsGeography` and `EnergyModelsInvestments`.
  The package is also designed for a simple integration if you utilize custom designed nodes or tranmission modes.

The package allows users to create the model based on input data in a few YAML files.
Timeseries in CSV files can also be referenced to.

The package requires the following YAML files:

- a case file with a user defined name, *e.g.*, `case.yml`; containing the case description,
- `storyline_config.yml`: containing information on how to merge scenarios,
- `global_data.yml`: defining global parameters such as emission limits or price,
- `resources.yml`: defining the resources used in the case, and
- `techs.yml`: defining default technologies to simplify the definition of the case.

In addition, when creating a case with `EnergyModelsGeography`, the following additional files are necessary:

- `transmission_modes.yml`: defining default transmission modes and
- `regions.yml`: defining default region types based on the included technologies.

The structure of the case file is different as described on *[File Format](@ref man-format)*.

The files should be contained in a folder named `Default`.
The parent folder of the `Default` folder is given as an input to the function creating the case.

## [YAML default feature](@id man-phil-yaml_default)

The case file describes the case to be built, including the technologies in the case or in the areas when using `EnergyModelsGeography` as well as the links between nodes, transmission between areas, etc.
However, the same technologies are often used several times in a case with only slight variations in parameters.
To simplify writing the case in such circumstances, we make use of the default feature of YAML files.

A default element can be defined by setting a &-tag after the name of the element
One example for a natural gas power plant using a [`RefNetworkNode`](@extref EnergyModelsBase.RefNetworkNode) is given by:

```yaml
Default_NG_PowerPlant: &Default_NG_PowerPlant
  type: RefNetworkNode
  capacity: 25
  OPEX_variable: 5.5
  OPEX_fixed: 0.5
  input:
      NG: 2
  output:
      Power: 1
      CO2: 1
```

Another element can then be defined to inherit the parameters from the default element by calling the &-tag with `<<: *`, such as:

```yaml
Test1:
  <<: *Default_NG_PowerPlant
```

Moreover, it is possible to overwrite default parameters in the following way:

```yaml
Test4:
  <<: *Default_NG_PowerPlant
  capacity: [10,15,20,30]
  OPEX_fixed: 0
  input:
    NG: 1.5
```

Here, `OPEX_variable` and `output` remain unchanged while the other values are redefined.

!!! warning "Overwriting default parameters"
    When redefining values from a default element that has more than one level, like in the example above with the `input` and `output` fields, it is important to remember that all levels higher than the one which one is replacing are redefined.
    This means that, in the example above, if the output was redefined as:

    ```yaml
    output:
      Power: 0.5
    ```

    then, the CO₂ part from the default element would not be kept and one would have to rewrite it to keep it.

## [Storylines](@id man-phil-storylines)

The package implements the concept of storylines to help conduct analysis on the cases.
It allows to replace specific values by specifying a storyline.
The values modified by storylines are contained in the same files as for the default storyline.
You only need to include the files and elements inside the files where you want values to be modified.
Those files should be in a subfolder of the parent directory with the name of the storyline.
The values of the storyline can be replaced in the default files in two ways:

- normal
- deep

The file `storyline_config.yml` specifies for each other file in which way they should be merged.

The *normal* merge has the same behaviour as the YAML default feature.
This means that only the first level is replaced and all subsequent levels must be repeated to be kept.

The *deep* merge on the other hand, goes through the whole tree structure and only replaces an existing value at the designated location.

!!! note "Using storylines"
    Storylines should not be confused with sensitivities.
    The aim of providing storylines is to provide general changes to technologies or time series.

    An example for a distinctive storyline would be to consider different cost of efficiency developments of a technology based on social changes.
    Hence, storylines can (and potentially should) include multiple changes to the input data.
    Examples for storylines can be found in *[Hydrogen and the decarbonization of the energy system in europe in 2050: A detailed model-based analysis](https://doi.org/10.1016/j.rser.2022.112779)* in which the two storylines *Technology Diversification* and *Renewable Push* are implemented.

    Sensitivities are used to understand the impact of an uncertainty on a specific parameter.
    In this case, variations on single parameter (or two) are implemented to be able to understand the impact.
    An example for a sensitivity is provided in *[Hydrogen for harvesting the potential of offshore wind: A North Sea case study](https://doi.org/10.1016/j.apenergy.2023.122484)* in which both electricity and hydrogen prices are varied.
