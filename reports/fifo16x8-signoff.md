# FIFO physical verification and release

The 20 ns `fifo16x8_m2` implementation passed the project checks on 3 December 2026. The college-server handoff directory is `/home/student/rtlKGD/release/fifo16x8_m2_20261203_01/`. Its GDSII file contains 454 logic cells, 828 row fillers, and all 27 top-level pin labels.

## Final results

| Check | Result |
| --- | --- |
| Assura DRC | Zero markers with the GPDK090 4.5 geometry deck |
| Assura LVS | Schematic and layout match using the power-connected CDL reference and the 90 nm standard-cell subcircuits |
| Assura ERC | Zero net or device findings across seven checks for floating MOS terminals, floating wells, and MOS, resistor, and diode connections directly between VDD and VSS |
| Innovus setup WNS | +15.613 ns slow, +16.951 ns typical |
| Innovus hold WNS | +0.087 ns fast, +0.056 ns typical |
| Innovus electrical timing limits | Zero max-capacitance, transition, fanout, and length violations in the setup report |
| Functional gate-level simulation | The typical post-fill SDF run passed at 1880 ns with `scan_en=0` |
| Stuck-at ATPG | 100.00% coverage across 4,268 modeled faults, 85 patterns, zero serial or parallel simulation mismatches |

Both timing checks reported zero TNS and zero violating paths. The functional timing views use the propagated 20 ns clock and the existing I/O delay, slew, and load assumptions. The unconstrained endpoint warnings covered scan pins only. The final Tessent cell report and the Verilog trace agree at all 146 scan positions.

## Closure changes

### Placement buffering

At 20 ns, typical setup WNS was +16.808 ns in the initial placement summary and +16.868 ns after optimization, with zero setup violations in both reports. Innovus inserted four `BUFX2` cells during its electrical optimization pass. That pass also considers driver load and signal transition time. The functional timing view holds `scan_en` at 0. [Placement Tcl](../rtlKGD/pnr/scripts/placement.tcl) · [Placement log entry](../docs/records/logs.txt)

The original `scan_en` net drove all 146 scan-enable pins. After buffering, 37 pins remained on `scan_en`, 48 were driven by `FE_OFC2_scan_en`, and 61 were driven by `FE_OFC3_scan_en`. The second buffer takes its input from the first buffer's output.

### Filler insertion and driver sizing

The first stream-out had 240 Assura markers for well and implant spacing. Inserting 831 library row fillers cleared the markers in the first repair run. The extracted timing report still showed seven capacitance violations already present in the original routed design. [Fill and export Tcl](../rtlKGD/pv/scripts/signoff_export.tcl)

The second scan buffer, `FE_OFC3_scan_en`, had 0.345 pF of extracted load at the slow corner. The `BUFX2` output limit was 0.294 pF, and the library's stronger `BUFX3` buffer had a 0.437 pF limit at that corner. Innovus used `ecoChangeCell -inst FE_OFC3_scan_en -cell BUFX3` to change the instance to the wider, functionally equivalent library cell. [Capacitance ECO Tcl](../rtlKGD/pnr/scripts/route_cap_eco.tcl)

| Cell replacement | Drivers changed | Width in the LEF | Slow-corner limit in Liberty |
| --- | ---: | --- | --- |
| `BUFX2` → `BUFX3` | 2 | 1.74 → 2.32 µm | 0.294 → 0.437 pF |
| `NOR2XL` → `NOR2X1` | 5 | 1.16 → 1.45 µm | 0.041 → 0.076 pF |

The larger cells use the same 2.61 µm row height. Innovus ran `refinePlace` to legalize the wider cells and `ecoRoute` to repair the affected wires. The gate netlist comparison verified all 454 instance connections. The final layout used 828 fillers, and re-extraction verified zero max-capacitance violations. [Timing Tcl](../rtlKGD/pv/scripts/postfill_timing.tcl)

### Simulation and ERC setup

The first SDF run sampled reset one nanosecond after assertion, before the routed status flags had settled. The verification copy of the testbench samples after one full 20 ns cycle with reset held low. Xcelium annotated the final SDF with zero errors and 156 warnings about negative timing limits being rounded to zero when the cell model uses split checks. The original testbench and design source were preserved.

The ERC commands were appended to a project copy of the PDK extraction deck. Assura used the extracted layout netlist and explicitly identified VDD as power and VSS as ground. Both the net and device reports list all seven checks. [ERC rules](../rtlKGD/pv/scripts/erc_checks.rul) · [Cadence Assura Physical Verification, Electrical rule checks](https://www.cadence.com/en_US/home/resources/datasheets/assura-physical-verification-ds.html#features)

## Evidence and run locations

| Artifact | College server path relative to `rtlKGD/` |
| --- | --- |
| Verified GDSII, netlists, timing files, reports, and checksums | `release/fifo16x8_m2_20261203_01/` |
| Pre-CTS placement log and buffering evidence | `pnr/runs/place_20261203_01/` |
| Original Assura DRC markers | `pv/runs/pv_routed_20261203_01/work/drc/` |
| Filler-only repair and capacitance report | `pv/runs/pv_routed_20261203_02/` |
| Original extracted capacitance report and seven driver replacements | `pnr/runs/route_20261203_02/` |
| Final GDS stream-out, native checks, DRC, LVS, ERC and extracted timing | `pv/runs/pv_routed_20261203_03/` |
| Final pattern statistics, scan order, STIL and Xcelium logs | `dft/runs/atpg_routed_20261203_02/` |
| Final SDF simulation, waveform and testbench copy | `sim/gls/gls_postfill_20261203_02/` |

GDSII SHA-256 `c2e08b370508b39adc5df82a7c4f92e8fd0ddd4fea821c0cd1076240cf5e528e`.
