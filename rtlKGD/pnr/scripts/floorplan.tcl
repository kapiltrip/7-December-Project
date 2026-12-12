# Launch from the floorplan run's work/ directory.
set import_db [file normalize ../inputs/fifo_import.enc.dat]
set site gsclib090site
set aspect_ratio 1.0
set row_utilization 0.55
set margin_um 6.0

if {[catch {
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign $import_db fifo16x8_m2

    if {[dbGet top.name] ne "fifo16x8_m2" ||
        [llength [dbGet top.insts.name]] != 448} {
        error "Unexpected design in the import checkpoint"
    }

    # Margins are left, bottom, right, and top. Leave room for the future ring.
    floorPlan -site $site -r $aspect_ratio $row_utilization \
        $margin_um $margin_um $margin_um $margin_um

    checkDesign -floorplan -noHtml -outfile ../reports/floorplan_checks.rpt
    defOut -floorplan ../outputs/fifo_floorplan.def
    puts "FIFO_CORE_BOX [join [dbGet top.fPlan.coreBox] { }]"
    puts "FIFO_DIE_BOX [join [dbGet top.fPlan.box] { }]"
    saveDesign ../db/fifo_floorplan.enc
    puts "FIFO_FLOORPLAN_COMPLETE top=[dbGet top.name] cells=[llength [dbGet top.insts.name]] placement=[dbGet -u top.insts.pStatus]"
} message]} {
    puts stderr "FIFO_FLOORPLAN_FAILED $message"
    exit 1
}
exit
