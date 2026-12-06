# Innovus and Quantus. Start in the extraction run's work directory.
if {[catch {
    if {[file tail [pwd]] ne "work" || [file exists ../db/fifo_extracted.enc.dat]} {
        error "Use a fresh extraction work directory"
    }
    file mkdir ../db ../outputs ../reports/setup ../reports/hold
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    set routed_db [file normalize ../inputs/fifo_routed.enc.dat]
    restoreDesign $routed_db fifo16x8_m2

    set lib_dir [file normalize ../inputs/lib]
    set rc_tech [file join $lib_dir gpdk090_9l.tch]
    foreach {corner temp} {typical 25 slow 125 fast 0} {
        create_library_set -name route_lib_$corner \
            -timing [list [file join $lib_dir $corner.lib]]
        create_rc_corner -name route_rc_$corner -T $temp -qx_tech_file $rc_tech
        create_delay_corner -name route_delay_$corner \
            -library_set route_lib_$corner -rc_corner route_rc_$corner
        create_analysis_view -name route_$corner \
            -constraint_mode functional -delay_corner route_delay_$corner
    }
    set_analysis_view -setup {route_slow route_typical} -hold {route_fast route_typical}
    set_interactive_constraint_modes {functional}
    set latency [file join $routed_db mmmc views func_typ latency.sdc]
    if {[file isfile $latency] && [file size $latency] > 0} {
        source $latency
    }
    set_propagated_clock [get_clocks fifo_clk]
    set_interactive_constraint_modes {}

    setDesignMode -process 90
    setExtractRCMode -engine postRoute -effortLevel medium -coupled true
    extractRC
    setDelayCalMode -SIAware false
    foreach corner {typical slow fast} {
        rcOut -rc_corner route_rc_$corner -spef ../outputs/fifo16x8_m2_$corner.spef
    }
    report_analysis_views > ../reports/analysis_views.rpt
    report_case_analysis > ../reports/case_analysis.rpt
    report_clocks > ../reports/clocks.rpt
    timeDesign -postRoute -expandedViews -outDir ../reports/setup -prefix routed_setup -numPaths 10
    timeDesign -postRoute -hold -expandedViews -outDir ../reports/hold -prefix routed_hold -numPaths 10
    saveDesign ../db/fifo_extracted.enc
} message]} {
    puts stderr "Extraction or post-route STA failed: $message"
    exit 1
}
exit 0
