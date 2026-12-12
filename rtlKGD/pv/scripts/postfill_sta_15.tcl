# Innovus and Quantus. Start in the physical verification run's work/timing.
if {[catch {
    if {[file tail [pwd]] ne "timing" || [file exists outputs]} {
        error "Use a fresh work/timing directory"
    }
    file mkdir outputs reports/setup reports/hold
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign [file normalize ../../db/fifo_filled.enc.dat] fifo16x8_m2
    set_analysis_view -setup {route_slow route_typical} -hold {route_fast route_typical}
    setDesignMode -process 90
    setExtractRCMode -engine postRoute -effortLevel medium -coupled true
    extractRC
    setDelayCalMode -SIAware false
    foreach corner {typical slow fast} {
        rcOut -rc_corner route_rc_$corner -spef outputs/fifo16x8_m2_$corner.spef
    }

    timeDesign -postRoute -expandedViews -outDir reports/setup -prefix filled_setup -numPaths 10
    timeDesign -postRoute -hold -expandedViews -outDir reports/hold -prefix filled_hold -numPaths 10
    check_timing -verbose > reports/coverage.rpt
    report_clocks > reports/clocks.rpt
    write_sdf -recompute_delay_calc \
        -min_view route_fast -typ_view route_typical -max_view route_slow \
        outputs/fifo16x8_m2_postfill.sdf
    set_analysis_view -setup {route_typical} -hold {route_typical}
    write_sdf -recompute_delay_calc \
        -min_view route_typical -typ_view route_typical -max_view route_typical \
        outputs/fifo16x8_m2_postfill_typical.sdf
} message]} {
    puts stderr "Post-fill timing failed: $message"
    exit 1
}
exit 0
