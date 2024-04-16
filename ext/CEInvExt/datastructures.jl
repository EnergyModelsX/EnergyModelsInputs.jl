"""
    InvCaseData <: CEM.AbstractExtraCaseData

Extra case data when using `EnergyModelsInvestments`

# Fields
- **'r::Real'** Discount rate to use in the investment analysis.
"""
struct InvCaseData <: CEM.AbstractExtraCaseData
    r::Real
end
