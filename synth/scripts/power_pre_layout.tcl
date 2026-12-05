# Run from work/ with this script staged in the sibling inputs/ directory.
set inputs [file dirname [file normalize [info script]]]
set reports [file normalize [file join $inputs .. reports]]
file mkdir $reports

set liberty [file join $inputs typical.lib]
set netlist [file join $inputs fifo16x8_m2_mapped.v]
set sdc [file join $inputs fifo16x8.sdc]
set vcd [file join $inputs fifo16x8_m2_a.vcd]

set_db library [list $liberty]
read_netlist -top fifo16x8_m2 $netlist
read_sdc -stop_on_errors $sdc
check_design -unresolved > [file join $reports design_checks.rpt]

report_power > [file join $reports power_default.rpt]

read_vcd -vcd_scope fifo16x8_m2_a_tb/dut $vcd
report_power > [file join $reports power_vcd.rpt]

puts "FIFO_POWER_COMPLETE"
exit 0
