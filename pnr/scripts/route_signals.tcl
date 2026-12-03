# Run from a fresh pnr/runs/route_<run_id>/work directory.
proc check_clock_geometry {clock_nets report_path} {
    deselectAll
    foreach net $clock_nets {
        selectNet $net
    }
    verify_drc -check_only selected_net -limit 0 -report $report_path
    deselectAll
}

set run_root [file normalize ..]
if {[file tail [pwd]] ne "work" ||
    [file dirname $run_root] ne "/home/student/rtlKGD/pnr/runs" ||
    ![string match route_* [file tail $run_root]] ||
    [file exists ../db/fifo_routed.enc.dat]} {
    error "Run from a fresh routing work directory"
}
file mkdir ../reports ../outputs ../db
setMultiCpuUsage -localCpu 1
setLibraryUnit -time 1ns -cap 1pf

# Start from the verified 20 ns CTS checkpoint.
restoreDesign /home/student/rtlKGD/pnr/runs/cts_20261203_02/db/fifo_cts.enc.dat fifo16x8_m2
set clock_nets [lsort [get_ccopt_clock_tree_nets *]]
if {$clock_nets ne {CTS_2 CTS_3 clk} ||
    [llength [get_ccopt_clock_tree_sinks *]] != 146} {
    error "Expected the verified 146-sink CTS tree"
}

# Record the database wire objects on two signals named by the clock DRC report.
set wire_report [open ../reports/pre_route_wire_objects.rpt w]
foreach net [concat $clock_nets {FE_OFN0_rst_n n_106}] {
    set net_ptr [dbGet -p top.nets.name $net]
    set wires [dbGet -e $net_ptr.wires]
    set layers [dbGet -e -u $net_ptr.wires.layer.name]
    puts $wire_report "$net wire_objects=[llength $wires] layers=$layers"
}
close $wire_report
check_clock_geometry $clock_nets ../reports/clock_drc_before.rpt

# This runs both NanoRoute passes in order.
# Global routing plans a coarse path through the routing regions for each net.
# Detailed routing assigns actual metal tracks and places vias between layers.
# During detailed routing, NanoRoute can also repair clock wire conflicts.
routeDesign -globalDetail

# Compare clock geometry before and after routing, then check the full layout.
check_clock_geometry $clock_nets ../reports/clock_drc_after.rpt
verify_drc -check_only all -limit 0 -report ../reports/routed_drc.rpt
verifyConnectivity -type regular -report ../reports/routed_connectivity.rpt
verifyConnectivity -type special -report ../reports/routed_pg_connectivity.rpt
checkRoute
report_ccopt_skew_groups -file ../reports/routed_skew_groups.rpt

# Export the routed DEF and gate netlist, then save the checkpoint for extraction.
defOut -floorplan -routing -scanChain ../outputs/fifo_routed.def
saveNetlist ../outputs/fifo16x8_m2_routed.v
saveDesign ../db/fifo_routed.enc
if {![file isdirectory ../db/fifo_routed.enc.dat]} {
    error "Expected fifo_routed.enc.dat after saveDesign"
}
puts "FIFO_ROUTED_CANDIDATE_SAVED"
exit 0
