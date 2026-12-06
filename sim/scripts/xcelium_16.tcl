# tclsh. Start in the same final ATPG work directory after Tessent.
proc read_file {path} {
    set channel [open $path r]
    set text [read $channel]
    close $channel
    return $text
}

proc trace_scan {verilog} {
    set successors {}
    foreach {statement instance ports} [regexp -all -inline -lineanchor \
        {^[ \t]*SDFFRHQX1[ \t]+(\S+)\s+\(([^;]*)\)\s*;} $verilog] {
        if {![regexp {\.SI\s*\(\s*([^)]+)\s*\)} $ports -> si] ||
            ![regexp {\.Q\s*\(\s*([^)]+)\s*\)} $ports -> q]} {
            error "Missing SI or Q on $instance"
        }
        set si [string trimleft [regsub -all {\s+} $si {}] "\\"]
        set q [string trimleft [regsub -all {\s+} $q {}] "\\"]
        if {[dict exists $successors $si]} {
            error "Multiple scan successors for $si"
        }
        dict set successors $si [list [string trimleft $instance "\\"] $q]
    }
    set order {}
    set net scan_in
    while {[dict exists $successors $net]} {
        lassign [dict get $successors $net] instance next_net
        dict unset successors $net
        lappend order $instance
        set net $next_net
    }
    if {$net ne "scan_out" || [llength $order] != 146 || [dict size $successors] != 0} {
        error "Expected a continuous 146-flop chain from scan_in to scan_out"
    }
    return $order
}

set work [pwd]
if {[file tail $work] ne "work"} {
    error "Start in the final ATPG work directory"
}
set netlist [file normalize ../inputs/netlist/fifo16x8_m2_scan.v]
set order [trace_scan [read_file $netlist]]
set tessent_order {}
foreach {row instance} [regexp -all -inline -line \
    {^[ \t]*[0-9]+[ \t]+fifo_scan_chain[ \t]+.*[ \t]SDFFRHQX1[ \t]+/(\S+)} \
    [read_file ../reports/scan_cells.rpt]] {
    lappend tessent_order [string trimleft $instance "\\"]
}
if {$order ne [lreverse $tessent_order]} {
    error "The final Verilog scan trace and Tessent order differ"
}

foreach dir {scan serial parallel} {
    if {[file exists $dir]} {
        error "Use a fresh simulation directory for $dir"
    }
}
file mkdir scan serial parallel
set lib [file normalize ../inputs/lib/typical.v]
set patterns [file normalize ../outputs]
cd scan
exec xrun -64bit -access +r -timescale 1ns/1ps -sdf_verbose -top fifo_gls_scan_tb \
    $lib $netlist ../../inputs/tb/fifo_gls_scan_tb.v +dump > xrun.console.log 2>@1
set result [read_file xrun.console.log]
if {[string first "PASS fifo_gls_scan_tb" $result] < 0 ||
    [string first "SDF statistics:" $result] < 0 ||
    [regexp {\*[EF],SDF} "$result\n[read_file sdf_scan.log]"]} {
    error "Functional GLS or SDF annotation needs review in work/scan"
}

foreach mode {serial parallel} {
    cd [file join $work $mode]
    set bench fifo16x8_m2_stuck_${mode}_tb.v
    foreach sidecar [glob -directory $patterns $bench.*] {
        file copy $sidecar .
    }
    set top fifo16x8_m2_fifo16x8_m2_stuck_${mode}_tb_v_ctl
    exec xrun -64bit -access +r -timescale 1ns/1ps -top $top \
        $lib $netlist [file join $patterns $bench] > xrun.console.log 2>@1
    if {[string first "No error between simulated and expected patterns" \
        [read_file xrun.console.log]] < 0} {
        error "ATPG $mode simulation needs review"
    }
}

cd $work
set report [open ../reports/xcelium_pass.rpt w]
puts $report "146 scan positions match. Functional GLS and both ATPG simulations passed."
close $report
