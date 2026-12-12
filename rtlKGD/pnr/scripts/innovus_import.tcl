# Launch from the run's work/ directory with the staged inputs beside it.
set run_dir [file normalize ..]
set input_dir [file join $run_dir inputs]
set report_dir [file join $run_dir reports]

if {[catch {
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf

    set init_top_cell fifo16x8_m2
    set init_design_settop 1
    set init_verilog [list [file join $input_dir netlist fifo16x8_m2_scan.v]]
    # The combined LEF defines routing layers, vias, sites, and cell abstracts.
    set init_lef_file [list [file join $input_dir lib gsclib090_translated.lef]]
    set init_mmmc_file [file join $input_dir pnr scripts import_mmmc.tcl]
    set init_pwr_net VDD
    set init_gnd_net VSS
    init_design

    set instance_count [llength [dbGet top.insts.name]]
    set cell_types [lsort -unique [dbGet top.insts.cell.name]]
    set port_count [llength [lsearch -all -inline -not -regexp \
        [dbGet top.terms.name] {^(VDD|VSS)$}]]
    if {[dbGet top.name] ne $init_top_cell || $instance_count != 448 ||
        [llength $cell_types] != 27 || $port_count != 25} {
        error "Unexpected imported design: [dbGet top.name], $instance_count instances, [llength $cell_types] masters, $port_count signal ports"
    }

    # Read the Genus SCANDEF and write out Innovus's copy for comparison.
    defIn [file join $input_dir constraints fifo16x8_m2_scan.scandef]
    defOut -scanChain [file join $report_dir imported_scan.def]

    checkDesign -netlist -physicalLibrary -timingLibrary -noHtml \
        -outfile [file join $report_dir import_checks.rpt]
    report_analysis_views > [file join $report_dir analysis_views.rpt]
    report_clocks > [file join $report_dir clocks.rpt]
    report_case_analysis > [file join $report_dir case_analysis.rpt]
    check_timing -verbose > [file join $report_dir constraint_checks.rpt]

    set checkpoint [file join $run_dir db fifo_import.enc]
    saveDesign $checkpoint
    puts "FIFO_IMPORT_COMPLETE top=[dbGet top.name] cells=$instance_count masters=[llength $cell_types] signal_ports=$port_count"
} message]} {
    puts stderr "FIFO_IMPORT_FAILED $message"
    exit 1
}
exit
