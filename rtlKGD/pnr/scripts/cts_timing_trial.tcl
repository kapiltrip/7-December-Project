# Measure timing sensitivity from the saved 20 ns CTS checkpoint.
# Run each case in its own subdirectory of the experiment's work directory.

proc report_trial_timing {directory prefix} {
    set setup_dir [file join $directory setup]
    set hold_dir [file join $directory hold]
    file mkdir $setup_dir $hold_dir
    timeDesign -postCTS -outDir $setup_dir -prefix $prefix -numPaths 10
    timeDesign -postCTS -hold -outDir $hold_dir -prefix $prefix -numPaths 10
}

if {[catch {
    set run_dir [file normalize ../..]
    set case_name $::env(FIFO_CTS_TRIAL)
    if {$case_name ni {period_control tight_clock hold_guardband} ||
        [file tail [pwd]] ne $case_name} {
        error "Run a named CTS timing trial from its own work directory"
    }

    set checkpoint /home/student/rtlKGD/pnr/runs/cts_20261203_02/db/fifo_cts.enc.dat
    set reports [file join $run_dir reports $case_name]
    set outputs [file join $run_dir outputs $case_name]
    file mkdir $reports $outputs

    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign $checkpoint fifo16x8_m2
    if {[llength [dbGet top.insts.name]] != 454 ||
        [llength [get_ccopt_clock_tree_sinks *]] != 146} {
        error "Expected the verified 454-cell CTS checkpoint with 146 clock sinks"
    }

    set expected_period 20.0
    if {$case_name in {period_control tight_clock}} {
        update_constraint_mode -name functional \
            -sdc_files [list [file join $run_dir inputs $case_name.sdc]]
        if {$case_name eq "tight_clock"} {
            set expected_period 3.0
        }
    }

    set_interactive_constraint_modes {functional}
    set clock [get_clocks fifo_clk]
    set_propagated_clock $clock
    if {$case_name eq "hold_guardband"} {
        set_clock_uncertainty -hold 0.250 $clock
    }
    set_interactive_constraint_modes {}
    if {abs([get_property $clock period] - $expected_period) > 0.000001} {
        error "Unexpected clock period for $case_name"
    }

    report_clocks > [file join $reports clocks.rpt]
    report_case_analysis > [file join $reports case_analysis.rpt]
    report_trial_timing [file join $reports before] trial_before

    if {$case_name eq "hold_guardband"} {
        optDesign -postCTS -hold -outDir [file join $reports optimization]
        report_trial_timing [file join $reports after] trial_after
        saveNetlist [file join $outputs fifo16x8_m2_hold_trial.v]
        defOut -floorplan -routing -scanChain [file join $outputs fifo_hold_trial.def]
        set checkpoint_dir [file join $run_dir db]
        file mkdir $checkpoint_dir
        saveDesign [file join $checkpoint_dir fifo_hold_trial.enc]
    }
    puts "FIFO_CTS_TRIAL_COMPLETE case=$case_name period=$expected_period cells=[llength [dbGet top.insts.name]]"
} message options]} {
    puts stderr "FIFO_CTS_TRIAL_FAILED $message"
    puts stderr [dict get $options -errorinfo]
    exit 1
}
exit 0
