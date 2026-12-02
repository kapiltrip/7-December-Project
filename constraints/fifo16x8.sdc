# Provisional I/O budget for the 90 nm baseline.
# The 20 ns clock period matches the passing testbench.
set_units -time ns -capacitance pF

create_clock -name fifo_clk -period 20.0 -waveform {0.0 10.0} [get_ports clk]
set fifo_clock [get_clocks fifo_clk]

# Assume the external source releases the asynchronous reset relative to clk.
# Keep reset recovery and removal checks enabled.
set fifo_inputs [get_ports {wr_en rd_en rst_n data_in*}]
set fifo_outputs [get_ports {full empty data_out*}]
if {[sizeof_collection $fifo_inputs] != 11 || [sizeof_collection $fifo_outputs] != 10} {
    error "Expected 11 timed input bits (including rst_n) and 10 output bits"
}

set_input_delay -clock $fifo_clock -min 0.20 $fifo_inputs
set_input_delay -clock $fifo_clock -max 2.00 $fifo_inputs
set_input_transition 0.10 $fifo_inputs

set_output_delay -clock $fifo_clock -min 0.00 $fifo_outputs
set_output_delay -clock $fifo_clock -max 2.00 $fifo_outputs
set_load 0.010 $fifo_outputs
