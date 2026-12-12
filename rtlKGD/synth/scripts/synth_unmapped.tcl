# Run inside Genus from the working directory for the generic export.
set inputs /home/student/rtlKGD/synth/runs/syn_genus_20261202_02/inputs
source [file join $inputs config design.tcl]

set_db library [list [file join $inputs lib ${corner}.lib]]
read_hdl [file join $inputs rtl ${top}.v]
elaborate $top
check_design -unresolved

read_sdc -stop_on_errors [file join $inputs constraints fifo16x8.sdc]
check_timing_intent -verbose

syn_generic
write_hdl -generic > ${top}_unmapped.v
