"""
    EMRH.get_future_value(case_desc::AbstractCaseDesc)

Returns the future values of the case description.
"""
EMRH.get_future_value(case_desc::AbstractCaseDesc) = case_desc.fut_val
