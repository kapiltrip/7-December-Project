# Run from the timing work directory of a filled physical verification run.
set run_root [file normalize ../..]
if {[file tail [pwd]] ne "timing" ||
    [file dirname $run_root] ne "/home/student/rtlKGD/pv/runs" ||
    ![string match pv_routed_* [file tail $run_root]] ||
    [file exists outputs]} {
    error "Run from a fresh physical verification timing directory"
}
file mkdir outputs reports/setup reports/hold
setMultiCpuUsage -localCpu 1
setLibraryUnit -time 1ns -cap 1pf
restoreDesign ../../db/fifo_filled.enc.dat fifo16x8_m2

# Re-extract the filled layout with the restored 90 nm timing views.
set_analysis_view -setup {route_slow route_typical} -hold {route_fast route_typical}
setDesignMode -process 90
setExtractRCMode -engine postRoute -effortLevel medium -coupled true
extractRC
setDelayCalMode -SIAware false
foreach corner {typical slow fast} {
    rcOut -rc_corner route_rc_$corner -spef outputs/fifo16x8_m2_$corner.spef
}
report_analysis_views > reports/analysis_views.rpt
report_clocks > reports/clocks.rpt
timeDesign -postRoute -expandedViews -outDir reports/setup -prefix filled_setup -numPaths 10
timeDesign -postRoute -hold -expandedViews -outDir reports/hold -prefix filled_hold -numPaths 10

# Export triplet delays for the handoff and nominal delays for functional GLS.
write_sdf -recompute_delay_calc -min_view route_fast -typ_view route_typical -max_view route_slow \
    outputs/fifo16x8_m2_postfill.sdf
set_analysis_view -setup {route_typical} -hold {route_typical}
write_sdf -recompute_delay_calc -min_view route_typical -typ_view route_typical -max_view route_typical \
    outputs/fifo16x8_m2_postfill_typical.sdf
foreach extension {typical.spef slow.spef fast.spef postfill.sdf postfill_typical.sdf} {
    set output outputs/fifo16x8_m2_$extension
    if {![file isfile $output] || [file size $output] == 0} {
        error "Missing post-fill timing output $output"
    }
}
puts "FIFO_POSTFILL_TIMING_COMPLETE"
exit 0
