# FIFO clock tree and timing comparison

Innovus 20.14 built and reopened the clock tree for `fifo16x8_m2`. The functional timing view uses the 90 nm typical corner at 1.0 V and 25 °C, with `scan_en=0`. At 20 ns, the restored checkpoint had 454 placed cells and passed setup and hold. The placed design had 452 cells and +16.868 ns setup slack at the same target. [logs.txt](../docs/records/logs.txt)

[Clock tree](#clock-tree) · [Timing comparisons](#timing-comparisons) · [Physical checks](#physical-checks) · [Run evidence](#run-evidence)

## Clock tree

An H-tree uses symmetric horizontal and vertical branches. An X-tree uses diagonal branches. Both use symmetry to balance clock arrival times. For this FIFO, CCOpt-CTS synthesized a buffered tree from the placed clock sinks. [Friedman, Fig. 13](https://hajim.rochester.edu/ece/sites/friedman/papers/ProIEEE.pdf#page=9) · [Innovus User Guide, p. 497](https://qn1-next.xuetangonline.com/17315629791804.pdf#page=497)

```text
clk
├─ CTS_ccl_a_buf_00004 (CLKBUFX12) → CTS_2 → 75 flop clock pins
└─ CTS_ccl_a_buf_00006 (CLKBUFX12) → CTS_3 → 71 flop clock pins
```

The clock tree reached all 146 flop clock pins. Skew was 4 ps, late insertion delay ranged from 85 to 90 ps, and maximum leaf slew was 72 ps against the 98 ps target reported by CCOpt. The exported netlist and the restored checkpoint both kept the placed order of the single 146-flop scan chain. [directory-structure.md](../docs/records/directory-structure.md#clock-tree-and-timing-trials)

## Timing comparisons

All three cases start from the verified CTS checkpoint and use the same library and I/O budgets. The 20 ns reload control reproduced the baseline timing after restoring CCOpt's source latencies. The period trial kept those latencies and scaled the waveform to a 50% duty cycle at 3 ns. [logs.txt](../docs/records/logs.txt)

| Case | Setup WNS | Hold WNS | Failing setup / hold paths | Cell additions |
| --- | ---: | ---: | ---: | --- |
| 20 ns CTS baseline | +16.873 ns | +0.057 ns | 0 / 0 | 2 `CLKBUFX12` clock buffers from placement |
| 3 ns period | −0.127 ns | +0.057 ns | 55 / 0 | 0 from the CTS baseline |
| 20 ns with 250 ps hold uncertainty, before → after repair | +16.873 ns → +16.873 ns | −0.193 ns → 0.000 ns | 0 / 195 → 0 / 0 | 130 `CLKBUFX2` buffers and 16 `DLY1X1` delay cells |

- **3 ns period.** Setup TNS was −2.000 ns. The worst path ran from `rd_en` to `data_out_reg[2]/D`. Register-to-register setup still passed with +1.378 ns WNS.
- **Hold repair.** Before repair, hold TNS was −13.361 ns. Innovus increased the trial from 454 to 600 cells and reported 0.000 ns hold WNS at the displayed precision. One added buffer, `FE_PHC0_rst_n`, drives `FE_PHN0_rst_n` from `rst_n`. The two `CLKBUFX12` instances serve the clock tree, and the added buffers and delay cells repair hold and removal timing. [Innovus User Guide, p. 108](https://qn1-next.xuetangonline.com/17315629791804.pdf#page=108)

## Physical checks

The three clock nets and VDD/VSS passed connectivity, and special-net geometry was clean. The native full-design geometry check reported 4,491 markers at placement and 4,261 after CTS. The focused clock-net check reported 148 markers, comprising 120 shorts and 28 spacing findings. Detailed routing in `route_20261203_01` cleared those markers and passed the full native geometry check. [logs.txt](../docs/records/logs.txt)

The 454-cell, 20 ns checkpoint was the input to routing. The routed layout and extracted timing reports are indexed in the project directory. [directory-structure.md](../docs/records/directory-structure.md#routing-and-extraction)

## Run evidence

Server paths are relative to `rtlKGD/`.

| Evidence | Server path |
| --- | --- |
| 20 ns checkpoint used for routing | `pnr/runs/cts_20261203_02/db/fifo_cts.enc.dat/` |
| CTS verification summary | `pnr/runs/cts_20261203_02/reports/cts_verification.txt` |
| Clock branch structure and geometry | `pnr/runs/cts_20261203_02/reports/qualification/cts/` |
| Verified period trial and comparison summary | `pnr/runs/cts_compare_20261203_03/reports/` |
| Hold timing before and after repair | `pnr/runs/cts_compare_20261203_01/reports/hold_guardband/` |
| Netlist showing the hold-repair cells | `pnr/runs/cts_compare_20261203_01/outputs/hold_guardband/fifo16x8_m2_hold_trial.v` |

[cts.tcl](../rtlKGD/pnr/scripts/cts.tcl) · [cts_timing_trial.tcl](../rtlKGD/pnr/scripts/cts_timing_trial.tcl)
