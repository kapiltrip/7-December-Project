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

The first stream-out had 240 Assura markers for well and implant spacing. Inserting 831 library row fillers cleared the markers in the first repair run. Its extracted timing still showed seven pre-existing capacitance violations. Two buffer drivers changed from `BUFX2` to `BUFX3`, and five gates changed from `NOR2XL` to `NOR2X1`. The incremental route preserved all 454 instance connections. The final fill and extraction used that route, with 828 fillers. [Capacitance ECO Tcl](../pnr/scripts/route_cap_eco.tcl) · [Fill and export Tcl](../pv/scripts/signoff_export.tcl) · [Timing Tcl](../pv/scripts/postfill_timing.tcl)

The first SDF run sampled reset one nanosecond after assertion, before the routed status flags had settled. The verification copy of the testbench samples after one full 20 ns cycle with reset held low. Xcelium annotated the final SDF with zero errors and 156 warnings about negative timing limits being rounded to zero when the cell model uses split checks. The original testbench and design source were preserved.

The ERC commands were appended to a project copy of the PDK extraction deck. Assura used the extracted layout netlist and explicitly identified VDD as power and VSS as ground. Both the net and device reports list all seven checks. [ERC rules](../pv/scripts/erc_checks.rul) · [Cadence Assura Physical Verification, Electrical rule checks](https://www.cadence.com/en_US/home/resources/datasheets/assura-physical-verification-ds.html#features)

## Evidence and run locations

| Artifact | College server path relative to `rtlKGD/` |
| --- | --- |
| Verified GDSII, netlists, timing files, reports, and checksums | `release/fifo16x8_m2_20261203_01/` |
| Original Assura DRC markers | `pv/runs/pv_routed_20261203_01/work/drc/` |
| Filler-only repair and capacitance report | `pv/runs/pv_routed_20261203_02/` |
| Final GDS stream-out, native checks, DRC, LVS, ERC and extracted timing | `pv/runs/pv_routed_20261203_03/` |
| Final pattern statistics, scan order, STIL and Xcelium logs | `dft/runs/atpg_routed_20261203_02/` |
| Final SDF simulation, waveform and testbench copy | `sim/gls/gls_postfill_20261203_02/` |

GDSII SHA-256 `c2e08b370508b39adc5df82a7c4f92e8fd0ddd4fea821c0cd1076240cf5e528e`.
