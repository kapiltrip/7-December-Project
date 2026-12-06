# Innovus. Start in the physical verification run's work directory.
if {[catch {
    if {[file tail [pwd]] ne "work" || [file exists ../db/fifo_filled.enc.dat]} {
        error "Use a fresh physical verification work directory"
    }
    file mkdir ../db ../outputs ../reports
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign [file normalize ../inputs/signoff_source.enc.dat] fifo16x8_m2

    set logic [lsort [dbGet top.insts.name]]
    addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILL
    set filled [dbGet top.insts.name]
    if {[lsort [lsearch -all -inline -not -glob $filled FILL*]] ne $logic ||
        [llength $filled] <= [llength $logic]} {
        error "Expected fillers and the same set of logic instances"
    }
    verify_drc -check_only all -limit 0 -report ../reports/filled_native_drc.rpt
    verifyConnectivity -type regular -report ../reports/filled_signal_connectivity.rpt
    verifyConnectivity -type special -report ../reports/filled_pg_connectivity.rpt

    set cell_layouts {}
    foreach master [lsort -unique [dbGet top.insts.cell.name]] {
        set layout [file normalize ../inputs/gds/$master.gds]
        if {![file readable $layout]} {
            error "Missing standard-cell GDS for $master"
        }
        lappend cell_layouts $layout
    }
    streamOut ../outputs/fifo16x8_m2.gds -mapFile ../inputs/soce_gds.map \
        -merge $cell_layouts -units 2000 -mode ALL
    saveNetlist ../outputs/fifo16x8_m2_pg.v -includePowerGround
    saveNetlist ../outputs/fifo16x8_m2_routed.v
    saveDesign ../db/fifo_filled.enc
} message]} {
    puts stderr "Filler insertion or GDSII export failed: $message"
    exit 1
}
exit 0
