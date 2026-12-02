# Lab 5 FIFO configuration, matching the passing self-checking testbench.
set top fifo16x8_m2
set address_width 4
set data_width 8
set clock_period_ns 20.0

# GPDK090 typical at 1.0 V and 25 C.
set standard_cells gsclib090
set corner typical
set liberty_sha256 55d833963eafd0398ec16b4c7a04dd7ad6bc2f51ffc89b70dc10d142150c3442
