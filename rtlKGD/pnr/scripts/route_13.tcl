# Innovus. Start in the new routing run's work directory.
proc report_clock_geometry {nets path} {
    deselectAll
    foreach net $nets {
        selectNet $net
    }
    verify_drc -check_only selected_net -limit 0 -report $path
    deselectAll
}

if {[catch {
    if {[file tail [pwd]] ne "work" || [file exists ../db/fifo_routed.enc.dat]} {
        error "Use a fresh routing work directory"
    }
    file mkdir ../db ../outputs ../reports
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign [file normalize ../inputs/fifo_cts.enc.dat] fifo16x8_m2

    set sinks [lsort -unique [get_ccopt_clock_tree_sinks *]]
    set clock_nets [lsort -unique [get_ccopt_clock_tree_nets *]]
    if {[llength $sinks] != 146 || "clk" ni $clock_nets} {
        error "Expected the verified 146-sink CTS checkpoint"
    }
    report_clock_geometry $clock_nets ../reports/clock_drc_before.rpt
    routeDesign -globalDetail
    if {[lsort -unique [get_ccopt_clock_tree_sinks *]] ne $sinks} {
        error "Routing changed the clock sink list"
    }
    report_clock_geometry $clock_nets ../reports/clock_drc_after.rpt
    verify_drc -check_only all -limit 0 -report ../reports/routed_drc.rpt
    verifyConnectivity -type regular -report ../reports/routed_connectivity.rpt
    verifyConnectivity -type special -report ../reports/routed_pg_connectivity.rpt
    checkRoute
    defOut -floorplan -routing -scanChain ../outputs/fifo_routed.def
    saveNetlist ../outputs/fifo16x8_m2_routed.v
    saveDesign ../db/fifo_routed.enc
} message]} {
    puts stderr "Routing failed: $message"
    exit 1
}
exit 0
