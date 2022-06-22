""" Extra Case Data when using InvestmentModels

# Fields
**'r::Real'** Discount rate to use in the investment analysis
"""
struct InvCaseData <: ExtraCaseDataType
    r::Real
end