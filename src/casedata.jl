
""" 
File used to define the data related to the case to solve

TO DO: Remove from package and include in the tests
"""

storyline = Storyline("Base")
T = TwoLevel(4, 1, SimpleTimes(24, 1))
case = BaseCase()
Extra_case_data = Dict("" => EmptyExtraCaseData())
                                  