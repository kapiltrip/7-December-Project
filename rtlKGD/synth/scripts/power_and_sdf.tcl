# Launch from the run's work/ directory after checking ../inputs/SHA256SUMS.
set inputs [file normalize [file join [file dirname [info script]] ../..]]
set run_dir [file dirname $inputs]
set reports [file join $run_dir reports]
set outputs [file join $run_dir outputs]

set liberty  [file join $inputs lib typical.lib]
set func_v   [file join $inputs netlist fifo16x8_m2_mapped.v]
set func_sdc [file join $inputs constraints fifo16x8_m2_mapped.sdc]
set scan_v   [file join $inputs netlist fifo16x8_m2_scan.v]
set base_sdc [file join $inputs constraints fifo16x8.sdc]
set rtl_vcd  [file join $inputs vcd fifo16x8_m2_a.vcd]

set_db library [list $liberty]

# ------------------------------------------------------------------
# 1. Functional mapped netlist (313 cells, syn_genus_20261202_02)
# ------------------------------------------------------------------
read_netlist -top fifo16x8_m2 $func_v
read_sdc -stop_on_errors $func_sdc
check_design -unresolved > [file join $reports func_checks.rpt]

# Export pre-layout SDF for timed GLS
write_sdf -timescale ns -nonegchecks -recrem split -edges check_edge > [file join $outputs fifo16x8_m2_mapped.sdf]

# Default (statistical) power report
report_power > [file join $reports power_func_default.rpt]

# VCD-based dynamic + leakage power from verified Xcelium RTL run
if {[catch {read_vcd -vcd_scope fifo16x8_m2_a_tb/dut $rtl_vcd} vcd_err]} {
    puts "WARN_FUNC_VCD: $vcd_err"
} else {
    report_power > [file join $reports power_func_vcd.rpt]
    puts "FUNC_VCD_POWER_OK"
}

# ------------------------------------------------------------------
# 2. Scan-inserted netlist (448 cells, scan_insert_20261202_02, scan_en=0)
# ------------------------------------------------------------------
delete_obj [get_db designs fifo16x8_m2]
read_netlist -top fifo16x8_m2 $scan_v
read_sdc -stop_on_errors $base_sdc
set_case_analysis 0 [get_ports scan_en]
set_case_analysis 0 [get_ports scan_in]
check_design -unresolved > [file join $reports scan_checks.rpt]

# Export pre-layout SDF for timed scan-disabled GLS
write_sdf -timescale ns -nonegchecks -recrem split -edges check_edge > [file join $outputs fifo16x8_m2_scan.sdf]

# Default (statistical) power report in functional mode
report_power > [file join $reports power_scan_default.rpt]

# VCD-based dynamic + leakage power in functional mode
if {[catch {read_vcd -vcd_scope fifo16x8_m2_a_tb/dut $rtl_vcd} vcd_err2]} {
    puts "WARN_SCAN_VCD: $vcd_err2"
} else {
    report_power > [file join $reports power_scan_vcd.rpt]
    puts "SCAN_VCD_POWER_OK"
}

puts "FIFO_POWER_AND_SDF_COMPLETE"
exit 0
