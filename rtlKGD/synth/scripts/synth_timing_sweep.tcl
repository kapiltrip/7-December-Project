# Run in a fresh Genus directory for each clock period.
set scripts [file dirname [file normalize [info script]]]
set inputs /home/student/rtlKGD/synth/runs/syn_genus_20261202_02/inputs
source [file join $inputs config design.tcl]

set_db library [list [file join $inputs lib ${corner}.lib]]
read_hdl [file join $inputs rtl ${top}.v]
elaborate $top
check_design -unresolved

set_units -time ns -capacitance pF
read_sdc -stop_on_errors [file join $scripts fifo16x8_sweep.sdc]
check_timing_intent -verbose

syn_generic
syn_map
report_area > area.rpt
report_qor > qor.rpt
write_hdl > ${top}_mapped.v
