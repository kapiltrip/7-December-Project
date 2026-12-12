# Launch from the chip plan run's work/ directory.
# The floorplan DEF has 0.29 um Metal2/Metal3 tracks starting at 0.145 um.
proc assign_signal_pins {pins side layer edge center} {
    set track_pitch 0.29
    set track_origin 0.145
    set pin_pitch 2.90
    set start [expr {$center - ([llength $pins] - 1) * $pin_pitch / 2.0}]
    set along [expr {$track_origin + $track_pitch * round(($start - $track_origin) / $track_pitch)}]
    set vertical_edge [expr {$side in {LEFT RIGHT}}]

    foreach pin $pins {
        set x [expr {$vertical_edge ? $edge : $along}]
        set y [expr {$vertical_edge ? $along : $edge}]
        # 0.14 x 0.60 um meets the 0.08 um^2 minimum pin metal area.
        editPin -pin [list $pin] -side $side -layer $layer -assign $x $y \
            -pinWidth 0.14 -pinDepth 0.60 -snap TRACK -fixedPin 1
        set along [expr {$along + $pin_pitch}]
    }
}

if {[catch {
    setMultiCpuUsage -localCpu 1
    setLibraryUnit -time 1ns -cap 1pf
    restoreDesign [file normalize ../inputs/fifo_floorplan.enc.dat] fifo16x8_m2

    lassign [join [dbGet top.fPlan.box] { }] left bottom right top_edge
    set x_center [expr {($left + $right) / 2.0}]
    set y_center [expr {($bottom + $top_edge) / 2.0}]
    setPinAssignMode -pinEditInBatch true
    assign_signal_pins \
        {data_in[7] data_in[6] data_in[5] data_in[4] data_in[3] data_in[2] data_in[1] data_in[0] wr_en} \
        LEFT Metal3 $left $y_center
    assign_signal_pins \
        {data_out[7] data_out[6] data_out[5] data_out[4] data_out[3] data_out[2] data_out[1] data_out[0] rd_en full empty} \
        RIGHT Metal3 $right $y_center
    assign_signal_pins {clk rst_n} TOP Metal2 $top_edge $x_center
    assign_signal_pins {scan_in scan_en scan_out} BOTTOM Metal2 $bottom $x_center
    setPinAssignMode -pinEditInBatch false

    checkPinAssignment -outFile ../reports/pin_checks.rpt
    defOut -floorplan ../outputs/fifo_pins.def
    saveDesign ../db/fifo_pins.enc
    puts "FIFO_PINS_COMPLETE top=[dbGet top.name]"
} message]} {
    puts stderr "FIFO_PINS_FAILED $message"
    exit 1
}
exit
