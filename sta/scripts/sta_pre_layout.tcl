# Run in a fresh directory for each netlist and clock period.
set scripts [file dirname [file normalize [info script]]]
set inputs /home/student/rtlKGD/synth/runs/syn_genus_20261202_02/inputs
set netlist $::env(FIFO_STA_NETLIST)

set_library_unit -time 1ns -cap 1pf
read_lib [file join $inputs lib typical.lib]
read_verilog $netlist
set_top_module fifo16x8_m2
read_sdc [file join $scripts fifo16x8_sweep.sdc]

report_clocks > clocks.rpt
check_timing -verbose > timing_checks.rpt
report_timing -late -max_paths 10 > setup.rpt
report_timing -early -max_paths 10 > hold.rpt
report_analysis_summary > timing_summary.rpt
