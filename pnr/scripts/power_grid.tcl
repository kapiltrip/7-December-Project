# Launch from the chip plan run's work/ directory after pin assignment.
proc create_ring_pin {supply x_center core_top} {
    set x_left [expr {$x_center - 0.50}]
    set x_right [expr {$x_center + 0.50}]
    set net [dbGet top.nets.name $supply -p]
    foreach wire [dbGet $net.sWires] {
        if {[dbGet $wire.layer.name] ne "Metal5"} {
            continue
        }
        lassign [join [dbGet $wire.box] { }] llx lly urx ury
        if {$lly >= $core_top && $llx <= $x_left && $urx >= $x_right} {
            createPGPin -geom Metal5 $x_left $lly $x_right $ury -net $supply $supply
            puts "FIFO_PG_PIN $supply Metal5 box=$x_left,$lly,$x_right,$ury"
            return
        }
    }
    error "Could not find the top Metal5 ring segment for $supply"
}

if {[catch {
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign ../db/fifo_pins.enc.dat fifo16x8_m2

    globalNetConnect VDD -type pgpin -pin VDD -all
    globalNetConnect VSS -type pgpin -pin VSS -all

    addRing -nets {VDD VSS} -type core_rings -follow core -center 0 \
        -layer {top Metal5 bottom Metal5 left Metal4 right Metal4} \
        -width 1.0 -spacing 0.50 -offset 1.0

    lassign [join [dbGet top.fPlan.coreBox] { }] core_left core_bottom core_right core_top
    set x_center [expr {($core_left + $core_right) / 2.0}]
    create_ring_pin VDD [expr {$x_center - 2.90}] $core_top
    create_ring_pin VSS [expr {$x_center + 2.90}] $core_top

    # Both supply rails in every used cell master are 0.36 um wide in Metal1.
    sroute -nets {VDD VSS} -connect {corePin} -corePinTarget {ring} \
        -corePinWidth 0.36 -allowLayerChange 1 -layerChangeRange {Metal1 Metal5}

    verifyConnectivity -type special -report ../reports/pg_connectivity.rpt
    verify_drc -check_only special -report ../reports/pg_drc.rpt
    defOut -floorplan -routing -scanChain ../outputs/fifo_chip_plan.def
    saveDesign ../db/fifo_chip_plan.enc
    puts "FIFO_POWER_GRID_COMPLETE top=[dbGet top.name]"
} message]} {
    puts stderr "FIFO_POWER_GRID_FAILED $message"
    exit 1
}
exit
