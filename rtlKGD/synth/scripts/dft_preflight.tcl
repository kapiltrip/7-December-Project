# Launch the staged script from the run's work/ directory.
set inputs [file normalize [file join [file dirname [info script]] ../..]]
set run_dir [file dirname $inputs]
if {[file tail $inputs] ne "inputs" ||
    [file normalize [pwd]] ne [file join $run_dir work]} {
    error "Launch the staged DFT script from the run's work directory"
}

source [file join $inputs config design.tcl]
set liberty [file join $inputs lib $corner.lib]
set rtl [file join $inputs rtl $top.v]
set sdc [file join $inputs constraints fifo16x8.sdc]
if {[lindex [exec sha256sum -- $liberty] 0] ne $liberty_sha256} {
    error "The staged Liberty file does not match the verified library"
}

set reports [file join $run_dir reports]
if {[file exists $reports]} {
    error "This run already has a reports directory"
}
file mkdir $reports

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
report_scan_setup > [file join $reports scan_setup.rpt]
report_scan_registers -pass_tdrc > [file join $reports scan_pass.rpt]
report_scan_registers -fail_tdrc > [file join $reports scan_fail.rpt]

puts FIFO_DFT_PREFLIGHT_COMPLETE
exit 0
