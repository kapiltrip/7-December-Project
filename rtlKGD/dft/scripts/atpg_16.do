# Tessent Shell. Start in the final ATPG run's work directory.
if {[file tail [pwd]] ne "work" || [file exists ../outputs/fifo16x8_m2_stuck.stil]} {
    error "Use a fresh ATPG work directory"
}
set_context patterns -scan
file mkdir ../reports ../outputs
read_cell_library ../inputs/lib/gsclib090_typical.mdt
read_verilog ../inputs/netlist/fifo16x8_m2_scan.v
set_current_design fifo16x8_m2

add_clocks 0 clk
add_clocks 1 rst_n
add_input_constraints scan_en -C0
add_scan_groups grp1 ../inputs/dft/scripts/fifo_scan.testproc
add_scan_chains fifo_scan_chain grp1 scan_in scan_out
set_system_mode analysis

report_drc_rules -summary > ../reports/drc_summary.rpt
report_scan_chains > ../reports/scan_chains.rpt
report_scan_cells fifo_scan_chain > ../reports/scan_cells.rpt
set_fault_type stuck
add_faults -all
create_patterns
report_statistics -detailed_analysis > ../reports/atpg_statistics.rpt
report_faults -all > ../reports/faults_all.rpt
write_patterns ../outputs/fifo16x8_m2_stuck_serial_tb.v -verilog -serial -replace
write_patterns ../outputs/fifo16x8_m2_stuck_parallel_tb.v -verilog -parallel -replace
write_patterns ../outputs/fifo16x8_m2_stuck.stil -stil -replace
exit -discard
