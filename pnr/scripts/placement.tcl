# Launch from the placement run's work/ directory.
if {[catch {
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign [file normalize ../inputs/fifo_chip_plan.enc.dat] fifo16x8_m2

    setPlaceMode -place_global_reorder_scan true
    place_opt_design

    checkPlace
    checkDesign -place -powerGround -noHtml -outfile ../reports/placement_checks.rpt
    reportCongestion -overflow > ../reports/congestion_overflow.rpt
    reportCongestion -hotSpot > ../reports/congestion_hotspots.rpt
    file mkdir ../reports/timing
    timeDesign -preCTS -outDir ../reports/timing -prefix fifo_placed -numPaths 10
    report_clocks > ../reports/clocks.rpt
    verifyConnectivity -type special -report ../reports/placed_pg_connectivity.rpt
    verify_drc -check_only special -report ../reports/placed_pg_drc.rpt

    set placement_status [dbGet -u top.insts.pStatus]
    if {"unplaced" in $placement_status} {
        error "Placement left one or more instances unplaced"
    }
    defOut -floorplan -routing -scanChain ../outputs/fifo_placed.def
    saveNetlist ../outputs/fifo16x8_m2_placed.v
    saveDesign ../db/fifo_placed.enc
    puts "FIFO_PLACEMENT_COMPLETE top=[dbGet top.name] cells=[llength [dbGet top.insts.name]] placement=$placement_status"
} message]} {
    puts stderr "FIFO_PLACEMENT_FAILED $message"
    exit 1
}
exit
