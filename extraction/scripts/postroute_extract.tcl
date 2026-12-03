# Run from extraction/runs/extract_<run_id>/work.
set run_root [file normalize ..]
if {[file tail [pwd]] ne "work" ||
    [file dirname $run_root] ne "/home/student/rtlKGD/extraction/runs" ||
    ![string match extract_* [file tail $run_root]] ||
    [file exists ../db/fifo_extracted.enc.dat]} {
    error "Run from a fresh extraction work directory"
}
file mkdir ../reports/setup ../reports/hold ../outputs ../db
setMultiCpuUsage -localCpu 1
setLibraryUnit -time 1ns -cap 1pf

# Reopen the detailed route and confirm its geometry and connectivity.
restoreDesign /home/student/rtlKGD/pnr/runs/route_20261203_01/db/fifo_routed.enc.dat fifo16x8_m2
verify_drc -check_only all -limit 0 -report ../reports/restored_route_drc.rpt
verifyConnectivity -type regular -report ../reports/restored_signal_connectivity.rpt
verifyConnectivity -type special -report ../reports/restored_pg_connectivity.rpt

# Set up three cell timing views with the same 90 nm wire RC model.
set libraries [file normalize ../inputs/lib]
set qrc_tech [file join $libraries gpdk090_9l.tch]
foreach {corner temperature} {typical 25 slow 125 fast 0} {
    create_library_set -name route_lib_$corner \
        -timing [list [file join $libraries $corner.lib]]
    create_rc_corner -name route_rc_$corner -T $temperature -qx_tech_file $qrc_tech
    create_delay_corner -name route_delay_$corner \
        -library_set route_lib_$corner -rc_corner route_rc_$corner
    create_analysis_view -name route_$corner \
        -constraint_mode functional -delay_corner route_delay_$corner
}
# Use slow and typical for setup, and fast and typical for hold.
set_analysis_view -setup {route_slow route_typical} -hold {route_fast route_typical}

# Use the saved 20 ns mode and the source latencies measured during CCOpt.
set_interactive_constraint_modes {functional}
source ../inputs/clock_source_latency.tcl
set_propagated_clock [get_clocks fifo_clk]
set_interactive_constraint_modes {}
report_analysis_views > ../reports/analysis_views.rpt
report_case_analysis > ../reports/case_analysis.rpt
report_clocks > ../reports/clocks.rpt

# RC extraction uses the routed wires and vias.
# R is interconnect resistance. C is capacitance, including coupling between nets.
setDesignMode -process 90
setExtractRCMode -engine postRoute -effortLevel medium -coupled true
extractRC

# Write the extracted parasitics to SPEF for each RC corner.
foreach corner {typical slow fast} {
    set spef ../outputs/fifo16x8_m2_$corner.spef
    rcOut -rc_corner route_rc_$corner -spef $spef
    if {![file exists $spef] || [file size $spef] == 0} {
        error "Missing extracted SPEF for $corner"
    }
}

# Post-route STA uses the extracted RC and the propagated clock delays.
setDelayCalMode -SIAware false
# Setup checks that data arrives early enough before the capture edge.
timeDesign -postRoute -expandedViews -outDir ../reports/setup -prefix routed_setup -numPaths 10
# Hold checks that the captured data stays stable long enough after the edge.
timeDesign -postRoute -hold -expandedViews -outDir ../reports/hold -prefix routed_hold -numPaths 10

# Print the critical paths for slow setup and fast hold.
report_timing -late -view route_slow -max_paths 5 > ../reports/slow_setup_paths.rpt
report_timing -early -view route_fast -max_paths 5 > ../reports/fast_hold_paths.rpt
saveDesign ../db/fifo_extracted.enc
puts "FIFO_POSTROUTE_EXTRACTION_COMPLETE"
exit 0
