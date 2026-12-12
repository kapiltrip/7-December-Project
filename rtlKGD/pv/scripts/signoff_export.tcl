# Export the verification inputs from the verified 20 ns routed design.
set root [file normalize ..]
if {[file tail [pwd]] ne "work" ||
    [file dirname $root] ne "/home/student/rtlKGD/pv/runs" ||
    ![string match pv_routed_* [file tail $root]]} {
    error "Run from a new physical verification work directory"
}
file mkdir ../db ../outputs ../reports
set outputs {fifo16x8_m2.gds fifo16x8_m2_pg.v fifo16x8_m2_routed.v}
foreach output $outputs {
    if {[file exists [file join ../outputs $output]]} {
        error "A verification export already exists for this run"
    }
}

setMultiCpuUsage -localCpu 1
setLibraryUnit -time 1ns -cap 1pf
set checkpoint [file normalize [file readlink ../inputs/routed.enc.dat]]
if {![string match /home/student/rtlKGD/pnr/runs/route_*/db/fifo_routed.enc.dat $checkpoint]} {
    error "Expected a routed project checkpoint"
}
restoreDesign $checkpoint fifo16x8_m2
if {[dbGet top.name] ne "fifo16x8_m2" || [llength [dbGet top.insts.name]] != 454} {
    error "Expected the verified 20 ns routed FIFO"
}

# Fill unused row sites to close gaps between the standard-cell wells and implants.
set routed_cells [lsort [dbGet top.insts.name]]
addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILL
set filled_cells [dbGet top.insts.name]
set logical_cells [lsort [lsearch -all -inline -not -glob $filled_cells FILL*]]
if {$logical_cells ne $routed_cells || [llength $filled_cells] <= [llength $routed_cells]} {
    error "Filler insertion must preserve the routed logic and add filler cells"
}
puts "FIFO_FILLER_COUNT [expr {[llength $filled_cells] - [llength $routed_cells]}]"
verify_drc -check_only all -limit 0 -report ../reports/filled_native_drc.rpt
verifyConnectivity -type regular -report ../reports/filled_signal_connectivity.rpt
verifyConnectivity -type special -report ../reports/filled_pg_connectivity.rpt
saveDesign ../db/fifo_filled.enc

# Stream the routed layout with the matching standard-cell layouts.
set cell_layouts {}
set gds_root [file normalize ../inputs/gds]
foreach master [lsort -unique [dbGet top.insts.cell.name]] {
    set layout [file join $gds_root $master.gds]
    if {![file readable $layout]} {
        error "Missing cell layout for $master"
    }
    lappend cell_layouts $layout
}
streamOut ../outputs/fifo16x8_m2.gds -mapFile ../inputs/soce_gds.map \
    -merge $cell_layouts -units 2000 -mode ALL
saveNetlist ../outputs/fifo16x8_m2_pg.v -includePowerGround
saveNetlist ../outputs/fifo16x8_m2_routed.v

foreach output $outputs {
    set path [file join ../outputs $output]
    if {![file isfile $path] || [file size $path] == 0} {
        error "Missing verification input $output"
    }
}
puts "FIFO_SIGNOFF_INPUTS_EXPORTED"
exit 0
