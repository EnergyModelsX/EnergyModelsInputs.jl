# [Philosophy](@id man-phil)

## [General design philosophy](@id man-phil-gen)

The main goal of `EnergyModelsInputs` is to simplify the creation of a model using the `EnergyModelsX` framework by reducing the requirement for detailed knowledge on the design of an `EnergyModelsX` model.
This approach allows users to focus on their analysis rather than the intricacies of coding, making the process more accessible and efficient.

## [Key Features](@id man-phil-features)

`EnergyModelsInputs` aims at reducing the required lines in the text file through a simplified, modular approach.
Its key features are given by

- Ease of Use: Create models using simple YAML files.
- Flexibility: Reference timeseries in CSV files.
- Modularity: Use predefined templates for common elements to streamline the process of creating model instances.
- Extensibility: Integrate with other packages like `EnergyModelsGeography` and `EnergyModelsInvestments`.
  The package is also designed for a simple integration if you utilize custom designed nodes or transmission modes.

The package requires the following YAML files:

- a case file with a user defined name, *e.g.*, `case.yml` which contains the case description,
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
default_ng_power_plant: &default_ng_power_plant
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
ng_pp_1:
  <<: *default_ng_power_plant
```

Moreover, it is possible to overwrite default parameters in the following way:

```yaml
ng_pp_2:
  <<: *default_ng_power_plant
  capacity: [10, 15, 20, 30]
  OPEX_fixed: 0
  input:
    NG: 1.5
```

Here, `OPEX_variable` and `output` remain unchanged while the other values are redefined.
It is furthermore possible to use defaults within a single file.

!!! warning "Overwriting default parameters"
    When redefining values from a default element that has more than one level, like in the example above with the `input` and `output` fields, it is important to remember that all levels higher than the one which one is replacing are redefined.
    This means that, in the example above, if the output was redefined as:

    ```yaml
    output:
      Power: 0.5
    ```

    then, the CO₂ part from the default element would not be kept and one would have to rewrite it to keep it.

It is not necessary to use the default feature from the YAML specifications.
Specifically, when you are not using `EnergyModelsGeography`, there is no benefit in using the default feature if you do not have different types of the same technology nodes.
It is instead also possible to describe each technology directly within the case file.
In this case, you can leave the file `techs.yml` empty.
When using `EnergyModelsGeography`, this also applies to the files `transmission_modes.yml` and `regions.yml`.

!!! warning "Uniqueness of default keys"
    Default keys must be unique.
    It is not possible that a key is present within another key.
    As an example, you cannot define `default_ccgt` and `default_ccgt_ccs` as `default_ccgt` is present within `default_ccgt_ccs`.

## [Storylines](@id man-phil-storylines)

The package implements the concept of storylines to help conduct analysis on the cases.
It allows to replace specific values by specifying a storyline.
The values modified by storylines are contained in the same files as for the default storyline.
You only need to include the files and elements inside the files where you want values to be modified.
Those files should be in a subfolder of the parent directory with the name of the storyline.

!!! note "Utilizing storylines with default features"
    The current implementation of the storylines require you to have the parameter you want to replace declared in the same file.
    Consider, *e.g.*, the case in which you use the default approach for a technology *tech* and do not specify any additional parameters for the technology in the case or regions files.
    In this case, it is **not** possible to replace any parameter in the case or region file.
    Instead you must replace the parameter in the `techs.yml` file.

    In above's example, it would be hence possible to replace the parameters *capacity*, *opex_fixed*, and *input* for the technology `ng_pp_2`, but no parameter for the technology `ng_pp_1`

The values of the storyline can be replaced in the default files in two ways:

- *normal*
- *deep*

The file `storyline_config.yml` specifies for each file in which way they should be merged.
The key is the name of the file or folder without the extension.
The key `case` is used for all files containing `case` in their name without their own key.
A missing key or a value other than `normal` and `deep` results in an `ArgumentError`.
Files in a folder of the storyline are ignored with a warning if the corresponding folder of the base storyline does not contain them.

The *normal* merge has the same behaviour as the YAML default feature.
This means that only the first level is replaced and all subsequent levels must be repeated to be kept.
The *deep* merge on the other hand, goes through the whole tree structure and only replaces an existing value at the designated location.

!!! warning "Caveats of storylines"
    **Storyline modes**:\
    You cannot use *normal* when the file includes tags to the default description through, *e.g.*, `<<: *default_ng_power_plant`.
    In this case, you **must** use *deep*.

    In addition, you cannot add new parameters in the *deep* mode.

    **Problems in reading**:\
    The current structure for merging storylines requires some styles to follow when utilizing the mode *deep*:

    1. The *Default* case file cannot include any comments behind the technology name where technologies are modified through the storyline and are based on default technologies.
       One example based on above's description is given by:

       ```yaml
       ng_pp_2: # Comment leading to an error
         <<: *default_ng_power_plant
       ```

       If the file includes such comments, you will receive a `KeyError` as the default feature is not loaded.
       The solution is to remove the comment or move it below the field name.

    2. The *Default* case technology names cannot have a space between the name and the semicolon **if** it uses the default feature.
       An example is given by:

       ```yaml
       ng_pp_2 :
         <<: *default_ng_power_plant
       ```

       In this case, you will receive the following `MethodError`:

       ```julia
       ERROR: MethodError: no method matching +(::Nothing, ::Int64)
       ```

       It is advised to never include a space.

    3. The *Default* files should not include a full line comment that is not aligned with the position.
       The following code

       ```yaml
       techs:
       # Erroneous comment
         ng_pp_2 :
           <<: *default_ng_power_plant
       ```

       can result in a `MethodError`:

       ```julia
       ERROR: MethodError: no method matching +(::Nothing, ::Int64)
       ```

       while

       ```yaml
       techs:
         # Erroneous code structure
         ng_pp_2 :
           <<: *default_ng_power_plant
       ```

       would not result in an error.
       This caveat does not occur in every instance.
       We are currently uncertain when it may occur and when not.
       It is hence advised to follow the rules outlined above.
    4. You cannot include the characters `&` or `<<:` in comments or element names if you use storylines with the *deep* configuration.
       This problem is related to the approach chosen for overwriting the parameters in the *deep* configuration.

!!! note "Using storylines"
    Storylines should not be confused with sensitivities.
    The aim of providing storylines is to provide general changes to technologies or time series.

    An example for a distinctive storyline would be to consider different cost of efficiency developments of a technology based on social changes.
    Hence, storylines can (and potentially should) include multiple changes to the input data.
    Examples for storylines can be found in *[Hydrogen and the decarbonization of the energy system in europe in 2050: A detailed model-based analysis](https://doi.org/10.1016/j.rser.2022.112779)* in which the two storylines *Technology Diversification* and *Renewable Push* are implemented.

    Sensitivities are used to understand the impact of an uncertainty on a specific parameter.
    In this case, variations on single parameter (or two) are implemented to be able to understand the impact.
    An example for a sensitivity is provided in *[Hydrogen for harvesting the potential of offshore wind: A North Sea case study](https://doi.org/10.1016/j.apenergy.2023.122484)* in which both electricity and hydrogen prices are varied.
