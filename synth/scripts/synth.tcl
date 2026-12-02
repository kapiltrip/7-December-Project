# Run from the run's work/ directory using its staged inputs/ copy of this script.
# Set FIFO_PREFLIGHT=1 for elaboration and SDC checks before mapping.
set inputs [file normalize [file join [file dirname [info script]] ../..]]
set run_dir [file dirname $inputs]
if {[file tail $inputs] ne "inputs" || [file normalize [pwd]] ne [file join $run_dir work]} {
    error "Launch the staged inputs/synth/scripts/synth.tcl from the run's work/ directory"
}
source [file join $inputs config design.tcl]

set liberty [file join $inputs lib $corner.lib]
set rtl [file join $inputs rtl $top.v]
set sdc [file join $inputs constraints fifo16x8.sdc]
foreach path [list $liberty $rtl $sdc] {
    if {![file isfile $path] || ![file readable $path]} {
        error "Cannot read $path"
    }
}
if {[lindex [exec sha256sum -- $liberty] 0] ne $liberty_sha256} {
    error "Stage the verified $standard_cells $corner Liberty view in inputs/lib/"
}

set preflight [expr {[info exists ::env(FIFO_PREFLIGHT)] && $::env(FIFO_PREFLIGHT) eq "1"}]
set reports [file join $run_dir reports]
if {$preflight} {
    set reports [file join $run_dir work preflight]
}
set outputs [file join $run_dir outputs]
if {[file exists $reports] || (!$preflight && [file exists $outputs])} {
    error "The selected run already has reports or outputs"
}
file mkdir $reports

puts "FIFO_INPUTS top=$top depth=[expr {1 << $address_width}] width=$data_width library=$standard_cells corner=$corner"
set_db library [list $liberty]
read_hdl $rtl
elaborate $top
check_design -unresolved > [file join $reports elaborate.rpt]

read_sdc -stop_on_errors $sdc
if {[get_db clocks .name] ne "fifo_clk" || abs([get_db clocks .period] - 1000.0 * $clock_period_ns) > 0.01} {
    error "Expected fifo_clk at $clock_period_ns ns after reading the SDC"
}
report_units > [file join $reports units.rpt]
report_clocks > [file join $reports clocks.rpt]
check_timing_intent -verbose > [file join $reports timing_intent.rpt]

if {$preflight} {
    write_sdc > [file join $reports checked.sdc]
    puts FIFO_PREFLIGHT_COMPLETE
} else {
    file mkdir $outputs
    syn_generic
    syn_map
    syn_opt

    check_design -all > [file join $reports mapped_checks.rpt]
    check_timing_intent -verbose > [file join $reports mapped_timing_intent.rpt]
    report_timing -max_paths 10 > [file join $reports timing.rpt]
    report_timing -unconstrained -max_paths 20 > [file join $reports unconstrained_timing.rpt]
    report_area > [file join $reports area.rpt]
    report_gates > [file join $reports gates.rpt]
    report_qor > [file join $reports qor.rpt]
    write_hdl > [file join $outputs ${top}_mapped.v]
    write_sdc > [file join $outputs ${top}_mapped.sdc]
    puts FIFO_SYNTHESIS_COMPLETE
}
