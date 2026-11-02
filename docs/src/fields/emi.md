# [`EnergyModelsInvestments` input](@id fields-emi)

[`EnergyModelsInvestments`](https://energymodelsx.github.io/EnergyModelsInvestments.jl/) extends the existing models with the investment model and investment data for the individual elements.
All types are described in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-emi_ext)*.

## Index

```@contents
Pages = [
    "emi.md",
]
Depth = 2:3
```

## [Energy models](@id fields-emi-model)

The parameters of the energy model are defined in the file `global_data.yml`.
The investment model [`InvestmentModel`](@extref EnergyModelsBase.InvestmentModel) requires the following fields.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `emission_limit` | `emission_limit` | Emission limit for each resource of type `ResourceEmit` in each strategic period. **Kind:** `{id: profile}` **Restrictions:** an entry for every resource of type `ResourceEmit` and no variations within a strategic period, that is, no operational, scenario, or representative variations. |
| `emission_price` | `emission_price` | Emission price for each resource of type `ResourceEmit` in each strategic period. **Kind:** `{id: profile}` |
| `co2_instance` | `co2_instance` | Id of the CO₂ resource. **Kind:** `id(resource)` **Optional:** the CO₂ resource must have the id `CO2` if the field is not provided. |
| `discount_rate` | `r` | Discount rate used in the investment optimization. **Kind:** `number` |

!!! warning "Specifying limits and prices"
    You **must** specify `emission_limit` and `emission_price` for all resources of type [`ResourceEmit`](@extref EnergyModelsBase.ResourceEmit).

## [Investment data](@id fields-emi-invdata)

Investment data are added to an element through the value `InvestmentData` (all nodes except storage nodes and all transmission modes) or `StorageInvestmentData` (storage nodes) in the field `additional_data`.
The individual investment data types are described in more detail in the *[documentation of `EnergyModelsBase`](@extref EnergyModelsBase lib-pub-emi_ext-inv_data)*.
The investment data are only created if the energy model is a subtype of [`AbstractInvestmentModel`](@extref EnergyModelsBase.AbstractInvestmentModel), *e.g.*, [`InvestmentModel`](@extref EnergyModelsBase.InvestmentModel).
Otherwise, the fields are ignored.
An element can only have a single investment data.

All fields of the investment data of the kind `profile` can only vary over strategic periods.
Operational, scenario, or representative variations are not allowed, as the investment data are accessed in strategic periods.

The fields are given for a capacity `<cap>`.
In the case of a single capacity, `<cap>` is `capacity`.
In the case of storage nodes, `<cap>` is `charge`, `level`, or `discharge`.

!!! note "Initial capacity"
    `EnergyModelsInvestments` introduces two different *[`AbstractInvData` subtypes](@extref EnergyModelsInvestments lib-pub-data-conc)*, [`StartInvData`](@extref EnergyModelsInvestments.StartInvData) and [`NoStartInvData`](@extref EnergyModelsInvestments.NoStartInvData).
    The specific type is automatically deduced from the available input fields.
    If you specify the field `invest_<cap>_initial`, it will always create a [`StartInvData`](@extref EnergyModelsInvestments.StartInvData), and hence, use the capacity specified through the field `invest_<cap>_initial` as exogenous capacity of an element.
    If you do not specify the field, it will create a [`NoStartInvData`](@extref EnergyModelsInvestments.NoStartInvData) and use the capacity field of the element as exogenous capacity.
    In this case, the capacity field of the element can only vary over strategic periods.

### [Investment modes](@id fields-emi-invdata-inv_mode)

The investment mode describes how the capacity can be added in each strategic period, *e.g.*, continuously between bounds or in discrete increments.
The individual investment modes are described in more detail in the *[documentation of `EnergyModelsInvestments`](@extref EnergyModelsInvestments lib-pub-inv_mode)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `invest_<cap>_investment_mode` | `inv_mode` | Investment mode of the capacity `<cap>` given as the name of the composite type without the suffix `Investment`. The implemented strings are `Continuous`, `SemiContinuous`, `SemiContinuousOffset`, `Discrete`, `Binary`, and `Fixed`. **Kind:** `enum(INVTYPE_MAP)` **Optional:** `Continuous` is used if the field is not provided. |

The implemented investment modes are:

- [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment) allows a continuous capacity addition between a minimum and a maximum value in each strategic period.
  The minimum capacity addition must be invested in each strategic period.
- [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment) allows a capacity addition that is either zero or between a minimum and a maximum value in each strategic period.
  The capital expenditures are linear in the added capacity and cross the origin.
  It introduces one binary variable for each strategic period.
- [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment) corresponds to `SemiContinuous` with an offset of the capital expenditures at an added capacity of zero.
  This allows you to account for economies of scale.
  It introduces one binary variable for each strategic period.
- [`Discrete`](@extref EnergyModelsInvestments.DiscreteInvestment) allows a capacity addition in integer multiples of an increment in each strategic period.
  It introduces one integer variable for each strategic period.
- [`Binary`](@extref EnergyModelsInvestments.BinaryInvestment) allows the model to decide whether to invest in a given capacity in each strategic period.
  It introduces one binary variable for each strategic period.
- [`Fixed`](@extref EnergyModelsInvestments.FixedInvestment) forces the model to invest in a given capacity in each strategic period.

The chosen investment mode determines which of the mode-specific fields are required (with `<>` corresponding to `invest_<cap>`):

| Investment mode | `<>_add` | `<>_increment` | `<>_min_add` | `<>_max_add` | `<>_CAPEX_offset` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [`Continuous`](@extref EnergyModelsInvestments.ContinuousInvestment) | no | no | yes | yes | no |
| [`SemiContinuous`](@extref EnergyModelsInvestments.SemiContinuousInvestment) | no | no | yes | yes | no |
| [`SemiContinuousOffset`](@extref EnergyModelsInvestments.SemiContinuousOffsetInvestment) | no | no | yes | yes | yes |
| [`Discrete`](@extref EnergyModelsInvestments.DiscreteInvestment) | no | yes | no | no | no |
| [`Binary`](@extref EnergyModelsInvestments.BinaryInvestment) | yes | no | no | no | no |
| [`Fixed`](@extref EnergyModelsInvestments.FixedInvestment) | yes | no | no | no | no |

A missing required field results in a warning followed by an error when creating the investment mode.
A field that is not required for the chosen investment mode is ignored.

### [Lifetime modes](@id fields-emi-invdata-life_mode)

The lifetime mode describes how the lifetime of an invested capacity is considered, that is, whether and when the capacity is retired and how reinvestments and the rest value are included in the costs.
The individual lifetime modes are described in more detail in the *[documentation of `EnergyModelsInvestments`](@extref EnergyModelsInvestments lib-pub-life_mode)*.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `invest_<cap>_lifetime_mode` | `life_mode` | Lifetime mode of the capacity `<cap>` given as the name of the composite type without the suffix `Life`. The implemented strings are `Unlimited`, `Study`, `Period`, and `Rolling`. **Kind:** `enum(LIFEMODE_MAP)` **Optional:** `Unlimited` is used if the field is not provided. |
| `invest_<cap>_lifetime` | `lifetime` | Lifetime of the capacity invested in a strategic period in the unit of the duration of the strategic periods. **Kind:** `profile` with variations only over strategic periods. **Required for:** `Study`, `Period`, and `Rolling`. |

The implemented lifetime modes are:

- [`Unlimited`](@extref EnergyModelsInvestments.UnlimitedLife) does not limit the lifetime of the invested capacity.
  The costs do not consider reinvestments or a rest value.
- [`Study`](@extref EnergyModelsInvestments.StudyLife) keeps the invested capacity for the whole study period with reinvestments at the end of its lifetime and consideration of the rest value.
- [`Period`](@extref EnergyModelsInvestments.PeriodLife) keeps the invested capacity only for the strategic period of the investment.
  The excess lifetime is considered in the rest value, while reinvestments are considered if the lifetime is shorter than the strategic period.
- [`Rolling`](@extref EnergyModelsInvestments.RollingLife) keeps the invested capacity in the subsequent strategic periods and retires it at the end of its lifetime, or at the end of the previous strategic period if the lifetime ends within a strategic period.

The chosen lifetime mode determines whether the lifetime is required:

| Lifetime mode | `invest_<cap>_lifetime` |
| :--- | :--- |
| [`Unlimited`](@extref EnergyModelsInvestments.UnlimitedLife) | no |
| [`Study`](@extref EnergyModelsInvestments.StudyLife) | yes |
| [`Period`](@extref EnergyModelsInvestments.PeriodLife) | yes |
| [`Rolling`](@extref EnergyModelsInvestments.RollingLife) | yes |

### [Investment data for single capacities](@id fields-emi-invdata-single)

Investment data for single capacities are used for all nodes except storage nodes and for all transmission modes through the value `InvestmentData` in the field `additional_data`.
The investment data type is [`SingleInvData`](@extref EnergyModelsBase.SingleInvData).
The fields use `capacity` as `<cap>`.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `invest_capacity_CAPEX` | `capex` | Capital expenditure per unit of added capacity in each strategic period. A missing field results in a warning and the value 0. **Kind:** `profile` with variations only over strategic periods. |
| `invest_capacity_max_installed` | `max_inst` | Maximum installed capacity in each strategic period. A missing field results in a warning and the value 0. **Kind:** `profile` with variations only over strategic periods. **Restrictions:** not below the exogenous capacity, that is, `invest_capacity_initial` or the capacity field of the element, in all strategic periods. |
| `invest_capacity_initial` | `initial` | Exogenous capacity of the element in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Optional:** the capacity field of the element is used as exogenous capacity if the field is not provided. |
| `invest_capacity_investment_mode` | `inv_mode` | Investment mode of the capacity given as the name of the composite type without the suffix `Investment`. The implemented strings are `Continuous`, `SemiContinuous`, `SemiContinuousOffset`, `Discrete`, `Binary`, and `Fixed`. **Kind:** `enum(INVTYPE_MAP)` **Optional:** `Continuous` is used if the field is not provided. |
| `invest_capacity_min_add` | `min_add` | Minimum capacity addition in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Restrictions:** not above `invest_capacity_max_add` in all strategic periods. **Required for:** `Continuous`, `SemiContinuous`, and `SemiContinuousOffset`. |
| `invest_capacity_max_add` | `max_add` | Maximum capacity addition in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Restrictions:** not below `invest_capacity_min_add` in all strategic periods. **Required for:** `Continuous`, `SemiContinuous`, and `SemiContinuousOffset`. |
| `invest_capacity_add` | `cap` | Capacity invested in a strategic period in addition to the exogenous capacity. The investment is forced for `Fixed` and decided by the model for `Binary`. **Kind:** `profile` with variations only over strategic periods. **Required for:** `Binary` and `Fixed`. |
| `invest_capacity_increment` | `increment` | Increment of the capacity addition in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Required for:** `Discrete`. |
| `invest_capacity_CAPEX_offset` | `capex_offset` | Offset of the capital expenditure at an added capacity of zero in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Required for:** `SemiContinuousOffset`. |
| `invest_capacity_lifetime_mode` | `life_mode` | Lifetime mode of the capacity given as the name of the composite type without the suffix `Life`. The implemented strings are `Unlimited`, `Study`, `Period`, and `Rolling`. **Kind:** `enum(LIFEMODE_MAP)` **Optional:** `Unlimited` is used if the field is not provided. |
| `invest_capacity_lifetime` | `lifetime` | Lifetime of the capacity invested in a strategic period in the unit of the duration of the strategic periods. **Kind:** `profile` with variations only over strategic periods. **Required for:** `Study`, `Period`, and `Rolling`. |

A `TransmissionMode` accepts in addition the following fields for distance independent contributions to the capital expenditures, as outlined for `EnergyModelsGeography` in the Section *[Transmission modes](@ref fields-emg-tm)*.
The contributions are added to the fields `invest_capacity_CAPEX` and `invest_capacity_CAPEX_offset` after these are scaled with the distance factor.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `invest_capacity_CAPEX_absolute` | `-` | Distance independent contribution to the capital expenditure per unit of added capacity in each strategic period. **Kind:** `profile` with variations only over strategic periods and without a CSV file. **Optional:** no contribution is added if the field is not provided. |
| `invest_capacity_CAPEX_offset_absolute` | `-` | Distance independent contribution to the offset of the capital expenditure in each strategic period. It is only used for `SemiContinuousOffset`. **Kind:** `profile` with variations only over strategic periods and without a CSV file. **Optional:** no contribution is added if the field is not provided. |

!!! danger "Using CSV files for capital expenditures for TransmissionMode"
    The string approach **cannot** be used for the fields `invest_capacity_CAPEX` and `invest_capacity_CAPEX_offset` of [`TransmissionMode`](@ref fields-emg-tm) investments.
    The reason for this is the multiplication with a distance factor and the potential distance independent contribution.
    You will receive in this case a `MethodError: no method matching *(::String, ::Int64)`.

### [Investment data for storage capacities](@id fields-emi-invdata-storage)

Investment data for storage capacities are used for all storage nodes through the value `StorageInvestmentData` in the field `additional_data`.
The investment data type is [`StorageInvData`](@extref EnergyModelsBase.StorageInvData).
The fields use `charge`, `level`, or `discharge` as `<cap>` for the respective storage capacity.
You only have to specify the fields for the capacities in which you want to include investments.

!!! note "Available capacities"
    Not all storage nodes include all three capacities.
    The available capacities are specified in the tables of the individual storage nodes.

!!! warning "Investments in a subset of capacities"
    Investment data for a capacity are created if any field starting with `invest_<cap>_` is provided.
    If you want to limit the investments to, *e.g.*, only the level capacity, you cannot specify any field starting with `invest_charge_` or `invest_discharge_`.

| Field | Parameter | Description |
| :--- | :--- | :--- |
| `invest_<cap>_CAPEX` | `capex` | Capital expenditure per unit of added capacity `<cap>` in each strategic period. A missing field results in a warning and the value 0. **Kind:** `profile` with variations only over strategic periods. |
| `invest_<cap>_max_installed` | `max_inst` | Maximum installed capacity `<cap>` in each strategic period. A missing field results in a warning and the value 0. **Kind:** `profile` with variations only over strategic periods. **Restrictions:** not below the exogenous capacity, that is, `invest_<cap>_initial` or the field `<cap>_capacity` of the node, in all strategic periods. |
| `invest_<cap>_initial` | `initial` | Exogenous capacity `<cap>` of the node in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Optional:** the field `<cap>_capacity` of the node is used as exogenous capacity if the field is not provided. |
| `invest_<cap>_investment_mode` | `inv_mode` | Investment mode of the capacity `<cap>` given as the name of the composite type without the suffix `Investment`. The implemented strings are `Continuous`, `SemiContinuous`, `SemiContinuousOffset`, `Discrete`, `Binary`, and `Fixed`. **Kind:** `enum(INVTYPE_MAP)` **Optional:** `Continuous` is used if the field is not provided. |
| `invest_<cap>_min_add` | `min_add` | Minimum addition of the capacity `<cap>` in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Restrictions:** not above `invest_<cap>_max_add` in all strategic periods. **Required for:** `Continuous`, `SemiContinuous`, and `SemiContinuousOffset`. |
| `invest_<cap>_max_add` | `max_add` | Maximum addition of the capacity `<cap>` in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Restrictions:** not below `invest_<cap>_min_add` in all strategic periods. **Required for:** `Continuous`, `SemiContinuous`, and `SemiContinuousOffset`. |
| `invest_<cap>_add` | `cap` | Capacity `<cap>` invested in a strategic period in addition to the exogenous capacity. The investment is forced for `Fixed` and decided by the model for `Binary`. **Kind:** `profile` with variations only over strategic periods. **Required for:** `Binary` and `Fixed`. |
| `invest_<cap>_increment` | `increment` | Increment of the addition of the capacity `<cap>` in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Required for:** `Discrete`. |
| `invest_<cap>_CAPEX_offset` | `capex_offset` | Offset of the capital expenditure of the capacity `<cap>` at an added capacity of zero in each strategic period. **Kind:** `profile` with variations only over strategic periods. **Required for:** `SemiContinuousOffset`. |
| `invest_<cap>_lifetime_mode` | `life_mode` | Lifetime mode of the capacity `<cap>` given as the name of the composite type without the suffix `Life`. The implemented strings are `Unlimited`, `Study`, `Period`, and `Rolling`. **Kind:** `enum(LIFEMODE_MAP)` **Optional:** `Unlimited` is used if the field is not provided. |
| `invest_<cap>_lifetime` | `lifetime` | Lifetime of the capacity `<cap>` invested in a strategic period in the unit of the duration of the strategic periods. **Kind:** `profile` with variations only over strategic periods. **Required for:** `Study`, `Period`, and `Rolling`. |
