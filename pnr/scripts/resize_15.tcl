# Innovus. Use only for driver resizes identified in the new STA report.
# FIFO_RESIZE_PLAN is a Tcl list of instance, current master, replacement master triples.
if {[catch {
    if {[file tail [pwd]] ne "work" || [file exists ../db/fifo_eco.enc.dat]} {
        error "Use a fresh ECO work directory"
    }
    set plan $::env(FIFO_RESIZE_PLAN)
    if {[llength $plan] == 0 || [llength $plan] % 3 != 0} {
        error "Supply one or more instance/current-master/replacement-master triples"
    }
    file mkdir ../db ../outputs ../reports
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign [file normalize ../inputs/fifo_extracted.enc.dat] fifo16x8_m2
    set instances [lsort [dbGet top.insts.name]]

    setEcoMode -refinePlace false -updateTiming false
    foreach {instance old_master new_master} $plan {
        set cell [dbGet -p top.insts.name $instance]
        if {[dbGet $cell.name] ne $instance || [dbGet $cell.cell.name] ne $old_master} {
            error "Unexpected instance or master for $instance"
        }
        ecoChangeCell -inst $instance -cell $new_master
        if {[dbGet $cell.cell.name] ne $new_master} {
            error "Resize failed for $instance"
        }
    }
    setEcoMode -reset
    refinePlace
    ecoRoute
    if {[lsort [dbGet top.insts.name]] ne $instances} {
        error "The resize changed the instance list"
    }
    checkRoute
    verify_drc -check_only all -limit 0 -report ../reports/eco_drc.rpt
    verifyConnectivity -type regular -report ../reports/eco_connectivity.rpt
    verifyConnectivity -type special -report ../reports/eco_pg_connectivity.rpt
    defOut -floorplan -routing -scanChain ../outputs/fifo_eco.def
    saveNetlist ../outputs/fifo16x8_m2_eco.v
    saveDesign ../db/fifo_eco.enc
} message]} {
    puts stderr "Driver resize ECO failed: $message"
    exit 1
}
exit 0
