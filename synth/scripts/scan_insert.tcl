# Launch the staged script from the run's work/ directory.
set inputs [file normalize [file join [file dirname [info script]] ../..]]
set run_dir [file dirname $inputs]
if {[file tail $inputs] ne "inputs" ||
    [file normalize [pwd]] ne [file join $run_dir work]} {
    error "Launch the staged scan script from the run's work directory"
}

source [file join $inputs config design.tcl]
set liberty [file join $inputs lib $corner.lib]
set rtl [file join $inputs rtl $top.v]
set sdc [file join $inputs constraints fifo16x8.sdc]
if {[lindex [exec sha256sum -- $liberty] 0] ne $liberty_sha256} {
    error "The staged Liberty file does not match the verified library"
}

set reports [file join $run_dir reports]
set outputs [file join $run_dir outputs]
foreach path [list $reports $outputs] {
    if {[file exists $path]} {
        error "This scan run already has reports or outputs"
    }
}
file mkdir $reports $outputs

set_db library [list $liberty]
read_hdl $rtl
elaborate $top
read_sdc -stop_on_errors $sdc

set_db dft_scan_style muxed_scan
define_dft test_clock -name fifo_scan_clk -period 50000 -controllable clk
define_dft test_mode -name fifo_reset_inactive -active high \
    -shared_input -lec_value no_value rst_n
define_dft shift_enable -name fifo_scan_enable -active high \
    -create_port -default -lec_value 0 scan_en

check_dft_rules -verbose > [file join $reports dft_rules.rpt]
syn_generic
syn_map
syn_opt

# 128 memory bits, 8 output bits, and two five-bit pointers.
set expected_scan_flops 146
define_dft scan_chain -name fifo_scan_chain -sdi scan_in -sdo scan_out \
    -create_ports -shift_enable fifo_scan_enable -domain fifo_scan_clk \
    -edge rise -max_length $expected_scan_flops
connect_scan_chains -preview
connect_scan_chains

set summary_report [file join $reports scan_summary.rpt]
report_scan_chains -summary > $summary_report
set handle [open $summary_report r]
set summary [read $handle]
close $handle
if {![regexp -line {^Reporting 1 scan chain \(muxed_scan\)\s*$} $summary] ||
    ![regexp -line [format {^\s+length:\s+%d\s*$} $expected_scan_flops] $summary]} {
    error "Expected one scan chain of $expected_scan_flops flip-flops"
}
report_scan_chains > [file join $reports scan_chain.rpt]
report_scan_setup > [file join $reports scan_setup.rpt]
check_design -unresolved > [file join $reports elaborate_scan.rpt]
report_qor > [file join $reports qor.rpt]
write_hdl > [file join $outputs fifo16x8_m2_scan.v]

puts FIFO_SCAN_INSERT_COMPLETE
exit 0
