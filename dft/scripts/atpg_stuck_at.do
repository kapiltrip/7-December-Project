# Launch from the run's work/ directory after checking ../inputs/SHA256SUMS.
set_context patterns -scan

# 1. Load compiled 90 nm ATPG cell library and verified scan netlist
read_cell_library gsclib090_typical.mdt
read_verilog ../inputs/netlist/fifo16x8_m2_scan.v
set_current_design fifo16x8_m2

# 2. Declare clock, async reset off-state, explicit capture scan_en=0, and 146-flop chain
add_clocks 0 clk
add_clocks 1 rst_n
add_input_constraints scan_en -C0
add_scan_groups grp1 ../inputs/dft/scripts/fifo_scan.testproc
add_scan_chains fifo_scan_chain grp1 scan_in scan_out

# 3. Run scan DRC and verify 146 scan cells from scan_in to scan_out
set_system_mode analysis
report_drc_rules -summary            > ../reports/drc_summary.rpt
report_scan_chains                   > ../reports/scan_chains.rpt
report_scan_cells fifo_scan_chain    > ../reports/scan_cells.rpt

# 4. Run stuck-at ATPG
set_fault_type stuck
add_faults -all
create_patterns

# 5. Save fault coverage and class breakdown reports
report_statistics -detailed_analysis > ../reports/atpg_statistics.rpt
report_faults -class AU              > ../reports/faults_au.rpt
report_faults -class UT              > ../reports/faults_ut.rpt
report_faults -all                   > ../reports/faults_all.rpt

# 6. Export patterns for Xcelium verification and tester handoff
write_patterns ../outputs/fifo16x8_m2_stuck_parallel_tb.v -verilog -parallel -replace
write_patterns ../outputs/fifo16x8_m2_stuck_serial_tb.v   -verilog -serial   -replace
write_patterns ../outputs/fifo16x8_m2_stuck.stil          -stil              -replace

puts "FIFO_ATPG_STUCK_COMPLETE"
exit -discard
