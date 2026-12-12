# Build the first FIFO clock tree in Innovus 20.14.
# Launch from /home/student/rtlKGD/pnr/runs/cts_<run_id>/work.
# The saved database is a candidate for routing after report review.

if {[catch {
    set runs_dir [file normalize /home/student/rtlKGD/pnr/runs]
    set work_dir [file normalize [pwd]]
    set run_dir [file dirname $work_dir]
    if {[file tail $work_dir] ne "work" || [file dirname $run_dir] ne $runs_dir ||
        ![string match cts_* [file tail $run_dir]]} {
        error "Launch from a fresh CTS run's work directory under $runs_dir"
    }

    set top fifo16x8_m2
    set placed_db [file join $runs_dir place_20261203_01 db fifo_placed.enc.dat]
    if {![file isdirectory $placed_db]} {
        error "Missing placed checkpoint $placed_db"
    }

    set report_dir [file join $run_dir reports]
    set output_dir [file join $run_dir outputs]
    set db_dir [file join $run_dir db]
    foreach dir [list $report_dir $output_dir $db_dir] {
        if {[file exists $dir] &&
            ([file type $dir] ne "directory" || [llength [glob -nocomplain -directory $dir *]] > 0)} {
            error "CTS outputs already exist at $dir. Use a fresh run directory."
        }
    }

    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign $placed_db $top
    if {[dbGet top.name] ne $top || [llength [dbGet top.insts.name]] != 452 ||
        "unplaced" in [dbGet -u top.insts.pStatus]} {
        error "Expected the verified 452-cell placed design for $top"
    }

    # Select the functional view, including its saved scan_en=0 constraint.
    set_analysis_view -setup {func_typ} -hold {func_typ}
    set clock [get_clocks fifo_clk]
    if {[sizeof_collection [get_clocks *]] != 1 || [sizeof_collection $clock] != 1} {
        error "Expected one SDC clock named fifo_clk"
    }
    set period [get_property $clock period]
    if {![string is double -strict $period] || abs($period - 20.0) > 0.000001} {
        error "Expected fifo_clk to have a 20 ns period. Reported period is $period."
    }

    set setup_dir [file join $report_dir timing setup]
    set hold_dir [file join $report_dir timing hold]
    file mkdir $setup_dir $hold_dir $output_dir $db_dir

    report_analysis_views > [file join $report_dir analysis_views.rpt]
    report_case_analysis > [file join $report_dir case_analysis.rpt]
    report_clocks > [file join $report_dir clocks_pre_cts.rpt]

    # The 90 nm kit models these clock cells in both Liberty and LEF.
    # Explicit lists let CCOpt size the buffered tree for the placed sinks.
    set_ccopt_property buffer_cells {CLKBUFX2 CLKBUFX3 CLKBUFX4 CLKBUFX6 CLKBUFX8 CLKBUFX12 CLKBUFX16 CLKBUFX20}
    set_ccopt_property inverter_cells {CLKINVX1 CLKINVX2 CLKINVX3 CLKINVX4 CLKINVX6 CLKINVX8 CLKINVX12 CLKINVX16 CLKINVX20}
    set clock_spec [file join $report_dir ccopt_spec.tcl]
    create_ccopt_clock_tree_spec -file $clock_spec
    source $clock_spec
    set clock_sinks [lsort -unique [get_ccopt_clock_tree_sinks *]]
    if {[llength [get_ccopt_clock_trees *]] != 1 || [llength $clock_sinks] != 146} {
        error "Expected one CCOpt clock tree and 146 sinks. Found [llength $clock_sinks] sinks."
    }
    ccopt_design -check_prerequisites
    ccopt_design -cts

    set cts_sinks [lsort -unique [get_ccopt_clock_tree_sinks *]]
    if {$cts_sinks ne $clock_sinks} {
        error "Clock sink membership changed during CTS"
    }
    set sink_report [open [file join $report_dir clock_sinks.rpt] w]
    puts $sink_report [join $cts_sinks \n]
    close $sink_report

    report_clocks > [file join $report_dir clocks_post_cts.rpt]
    report_ccopt_clock_trees -file [file join $report_dir clock_trees.rpt]
    report_ccopt_skew_groups -file [file join $report_dir skew_groups.rpt]
    timeDesign -postCTS -outDir $setup_dir -prefix fifo_cts_setup -numPaths 10
    timeDesign -postCTS -hold -outDir $hold_dir -prefix fifo_cts_hold -numPaths 10

    checkPlace
    checkDesign -place -powerGround -noHtml -outfile [file join $report_dir cts_placement.rpt]
    verifyConnectivity -type special -report [file join $report_dir cts_pg_connectivity.rpt]
    verify_drc -check_only all -report [file join $report_dir cts_drc.rpt]
    if {"unplaced" in [dbGet -u top.insts.pStatus]} {
        error "CTS left one or more instances unplaced"
    }

    defOut -floorplan -routing -scanChain [file join $output_dir fifo_cts.def]
    saveNetlist [file join $output_dir fifo16x8_m2_cts.v]
    saveDesign [file join $db_dir fifo_cts.enc]
    if {![file isdirectory [file join $db_dir fifo_cts.enc.dat]]} {
        error "Innovus did not create the expected CTS checkpoint"
    }
    puts "FIFO_CTS_CANDIDATE_SAVED top=$top sinks=[llength $cts_sinks] cells=[llength [dbGet top.insts.name]]"
} message options]} {
    puts stderr "FIFO_CTS_FAILED $message"
    puts stderr [dict get $options -errorinfo]
    exit 1
}
exit 0
