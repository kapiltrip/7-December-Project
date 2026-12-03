# Source this after the scan chain has been connected and checked.
# The scan insertion script supplies the run's $outputs directory.
set scan_def [file join $outputs fifo16x8_m2_scan.scandef]
set functional_sdc [file join $outputs fifo16x8_m2_scan.sdc]

write_scandef > $scan_def
write_sdc > $functional_sdc

set sdc_file [open $functional_sdc a]
puts $sdc_file "\n# Functional timing mode with scan disabled."
puts $sdc_file {set_case_analysis 0 [get_ports scan_en]}
close $sdc_file
