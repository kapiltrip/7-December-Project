# Shared constraints for one clock-period case.
set period $::env(FIFO_CLOCK_NS)
if {![string is double -strict $period] || $period <= 0.0} {
    error "FIFO_CLOCK_NS must be a positive number in ns"
}
create_clock -name fifo_clk -period $period \
    -waveform [list 0.0 [expr {$period / 2.0}]] [get_ports clk]
set fifo_clock [get_clocks fifo_clk]

set fifo_inputs [get_ports {wr_en rd_en rst_n data_in*}]
set fifo_outputs [get_ports {full empty data_out*}]
if {[sizeof_collection $fifo_inputs] != 11 ||
    [sizeof_collection $fifo_outputs] != 10} {
    error "Expected 11 timed input bits and 10 output bits"
}

set_input_delay -clock $fifo_clock -min 0.20 $fifo_inputs
set_input_delay -clock $fifo_clock -max 2.00 $fifo_inputs
set_input_transition 0.10 $fifo_inputs

set_output_delay -clock $fifo_clock -min 0.00 $fifo_outputs
set_output_delay -clock $fifo_clock -max 2.00 $fifo_outputs
set_load 0.010 $fifo_outputs
