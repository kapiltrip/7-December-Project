# Restore each saved layout in a fresh Innovus session. The checkpoint is read only.
# Set FIFO_POWER_STAGE and FIFO_POWER_STEP, then launch from work/<stage>.
proc require_file {path} {
    if {![file isfile $path] || [file size $path] == 0} {
        error "Missing required file: $path"
    }
}

set run [file normalize [file join [file dirname [info script]] ../../..]]
set project [file normalize [file join $run ../../..]]
set stage $::env(FIFO_POWER_STAGE)
set step $::env(FIFO_POWER_STEP)
set stage_specs [dict create \
    placement {pnr/runs/place_20261203_01/db/fifo_placed.enc.dat func_typ 452} \
    cts {pnr/runs/cts_20261203_02/db/fifo_cts.enc.dat func_typ 454} \
    routed {pnr/runs/route_20261203_02/db/fifo_routed.enc.dat route_typical 454} \
    postfill {pv/runs/pv_routed_20261203_03/db/fifo_filled.enc.dat route_typical 1282}]

if {[file tail $project] ne "rtlKGD" ||
    ![string match power_stage_* [file tail $run]] ||
    ![dict exists $stage_specs $stage] ||
    [file normalize [pwd]] ne [file join $run work $stage] ||
    $step ni {prepare report} || ($stage eq "postfill" && $step eq "prepare")} {
    error "Start from the work directory for a valid power stage and step"
}

lassign [dict get $stage_specs $stage] db_relative view expected_instances
set checkpoint [file join $project $db_relative]
set reports [file join $run reports $stage]
set outputs [file join $run outputs $stage]
set routed_spef [file join $outputs fifo16x8_m2_typical.spef]
set output_report [file join $reports power.rpt]
set sdf [file join $outputs fifo16x8_m2_scan.sdf]
if {($step eq "prepare" && [file exists $sdf]) ||
    ($step eq "report" && [file exists $output_report])} {
    error "Use a new run before replacing existing results"
}

set top fifo16x8_m2
setMultiCpuUsage -localCpu 1
setLibraryUnit -time 1ns -cap 1pf
restoreDesign $checkpoint $top
set_analysis_view -setup $view -hold $view
set_interactive_constraint_modes {functional}
set_case_analysis 0 [get_ports {scan_en scan_in}]
set clock [get_clocks fifo_clk]
if {$stage ne "placement"} {
    set_propagated_clock $clock
}
set_interactive_constraint_modes {}

set period [get_property $clock period]
set instances [llength [dbGet top.insts.name]]
if {[dbGet top.name] ne $top || ![string is double -strict $period] ||
    abs($period - 20.0) > 0.000001 || $instances != $expected_instances} {
    error "Unexpected restored design, period, or instance count: stage=$stage period=$period instances=$instances"
}
setDesignMode -process 90
setDelayCalMode -SIAware false

# The early stages use estimated wire RC. The routed stages use extracted wire RC.
switch -- $stage {
    placement -
    cts {
        setExtractRCMode -engine preRoute
        extractRC
    }
    routed {
        if {$step eq "prepare"} {
            setExtractRCMode -engine postRoute -effortLevel medium -coupled true
            extractRC
            rcOut -rc_corner route_rc_typical -spef $routed_spef
            require_file $routed_spef
        } else {
            require_file $routed_spef
            spefIn $routed_spef -rc_corner route_rc_typical
        }
    }
    postfill {
        set spef [file join $run inputs postfill fifo16x8_m2_typical.spef]
        require_file $spef
        spefIn $spef -rc_corner route_rc_typical
    }
}

puts "FIFO_POWER_DESIGN stage=$stage top=$top view=$view period_ns=$period instances=$instances"
if {$step eq "prepare"} {
    write_sdf -recompute_delay_calc -min_view $view -typ_view $view -max_view $view $sdf
    require_file $sdf
} else {
    report_analysis_views > [file join $reports analysis_views.rpt]
    report_clocks > [file join $reports clocks.rpt]
    report_case_analysis > [file join $reports case_analysis.rpt]

    set vcd [file join $outputs fifo_gls_scan.vcd]
    require_file $vcd
    set_power_analysis_mode -reset
    set_power_analysis_mode -method static -analysis_view $view \
        -create_gui_db false -report_missing_nets true -precision 8
    read_activity_file -format VCD -scope fifo_gls_scan_tb/dut $vcd
    report_power -format detailed -outfile $output_report
    require_file $output_report
}
puts "FIFO_POWER_COMPLETE stage=$stage step=$step"
exit 0
