# Innovus. Start in the new CTS run's work directory.
if {[catch {
    if {[file tail [pwd]] ne "work" || [file exists ../db/fifo_cts.enc.dat]} {
        error "Use a fresh CTS work directory"
    }
    file mkdir ../db ../outputs ../reports/setup ../reports/hold
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign [file normalize ../inputs/fifo_placed.enc.dat] fifo16x8_m2

    if {[dbGet top.name] ne "fifo16x8_m2" ||
        [llength [dbGet top.insts.name]] != 452 ||
        "unplaced" in [dbGet -u top.insts.pStatus]} {
        error "Expected the verified 452-cell Step 10 checkpoint"
    }
    set_analysis_view -setup {func_typ} -hold {func_typ}
    set clock [get_clocks fifo_clk]
    if {[sizeof_collection [get_clocks *]] != 1 ||
        [sizeof_collection $clock] != 1 ||
        abs([get_property $clock period] - 20.0) > 0.000001} {
        error "Expected one 20 ns clock named fifo_clk"
    }
    report_case_analysis > ../reports/case_analysis.rpt
    report_clocks > ../reports/clocks_pre_cts.rpt

    set_ccopt_property buffer_cells \
        {CLKBUFX2 CLKBUFX3 CLKBUFX4 CLKBUFX6 CLKBUFX8 CLKBUFX12 CLKBUFX16 CLKBUFX20}
    set_ccopt_property inverter_cells \
        {CLKINVX1 CLKINVX2 CLKINVX3 CLKINVX4 CLKINVX6 CLKINVX8 CLKINVX12 CLKINVX16 CLKINVX20}
    create_ccopt_clock_tree_spec -file ../reports/ccopt_spec.tcl
    source ../reports/ccopt_spec.tcl
    set sinks [lsort -unique [get_ccopt_clock_tree_sinks *]]
    if {[llength [get_ccopt_clock_trees *]] != 1 || [llength $sinks] != 146} {
        error "Expected one clock tree and 146 sinks"
    }
    ccopt_design -check_prerequisites
    ccopt_design -cts
    if {[lsort -unique [get_ccopt_clock_tree_sinks *]] ne $sinks ||
        "unplaced" in [dbGet -u top.insts.pStatus]} {
        error "CTS changed the sink list or left a cell unplaced"
    }

    report_ccopt_clock_trees -file ../reports/clock_trees.rpt
    report_ccopt_skew_groups -file ../reports/skew_groups.rpt
    report_clocks > ../reports/clocks_post_cts.rpt
    timeDesign -postCTS -outDir ../reports/setup -prefix cts_setup -numPaths 10
    timeDesign -postCTS -hold -outDir ../reports/hold -prefix cts_hold -numPaths 10
    checkPlace
    verifyConnectivity -type special -report ../reports/cts_pg_connectivity.rpt
    verify_drc -check_only all -report ../reports/cts_drc.rpt
    defOut -floorplan -routing -scanChain ../outputs/fifo_cts.def
    saveNetlist ../outputs/fifo16x8_m2_cts.v
    saveDesign ../db/fifo_cts.enc
} message]} {
    puts stderr "CTS failed: $message"
    exit 1
}
exit 0
