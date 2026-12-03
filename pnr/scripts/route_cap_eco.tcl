# Run from a fresh route run to repair the max-capacitance failures.
set run_root [file normalize ..]
if {[file tail [pwd]] ne "work" ||
    [file dirname $run_root] ne "/home/student/rtlKGD/pnr/runs" ||
    ![string match route_* [file tail $run_root]] ||
    [file exists ../db/fifo_routed.enc.dat]} {
    error "Run from a fresh routing work directory"
}
file mkdir ../db ../outputs ../reports
setMultiCpuUsage -localCpu 1
setLibraryUnit -time 1ns -cap 1pf
restoreDesign /home/student/rtlKGD/extraction/runs/extract_20261203_01/db/fifo_extracted.enc.dat fifo16x8_m2

# Replace only the drivers named by the extracted max-capacitance report.
# The replacement masters have the same logic functions and signal pins.
set resize_plan {
    FE_OFC3_scan_en BUFX2 BUFX3
    FE_OFC0_rst_n   BUFX2 BUFX3
    g7065__2398     NOR2XL NOR2X1
    g7307__2802     NOR2XL NOR2X1
    g7311__5526     NOR2XL NOR2X1
    g7196__4319     NOR2XL NOR2X1
    g7323__6417     NOR2XL NOR2X1
}
set routed_cells [lsort [dbGet top.insts.name]]
setEcoMode -refinePlace false -updateTiming false
foreach {inst old_master new_master} $resize_plan {
    set ptr [dbGet -p top.insts.name $inst]
    if {[dbGet $ptr.cell.name] ne $old_master} {
        error "Expected $inst to use $old_master"
    }
    ecoChangeCell -inst $inst -cell $new_master
    if {[dbGet $ptr.cell.name] ne $new_master} {
        error "Resize failed for $inst"
    }
    puts "FIFO_RESIZED $inst $old_master $new_master"
}
setEcoMode -reset

# Legalize the wider drivers and repair the affected detailed routes.
refinePlace
ecoRoute
verify_drc -check_only all -limit 0 -report ../reports/routed_drc.rpt
verifyConnectivity -type regular -report ../reports/routed_connectivity.rpt
verifyConnectivity -type special -report ../reports/routed_pg_connectivity.rpt
checkRoute

if {[lsort [dbGet top.insts.name]] ne $routed_cells} {
    error "The capacitance repair changed the instance list"
}
defOut -floorplan -routing -scanChain ../outputs/fifo_routed.def
saveNetlist ../outputs/fifo16x8_m2_routed.v
saveDesign ../db/fifo_routed.enc
if {![file isdirectory ../db/fifo_routed.enc.dat]} {
    error "Expected fifo_routed.enc.dat after saveDesign"
}
puts "FIFO_CAPACITANCE_ECO_ROUTED"
exit 0
