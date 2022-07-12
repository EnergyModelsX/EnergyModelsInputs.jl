
""" 
File used to define the data related to the case to solve

TO DO: Should it be also read from other input files?
"""

storyline = Storyline("Base")
T = UniformTwoLevel(1, 4, 1, UniformTimes(1, 24, 1))
case = BaseCase()
Extra_case_data = Dict("" => EmptyExtraCaseData())
                                  