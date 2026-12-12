# Project directory structure

[Project index](../../README.md) · [Local workspace](#local-workspace-and-github) · [College server](#college-server) · [Server log](logs.txt) · [Synthesis file locations](#synthesis-file-locations) · [Saved synthesis command](#saved-90-nm-synthesis-command) · [Pre-layout STA](#pre-layout-sta-and-area-sweep) · [Formal equivalence](#formal-equivalence-of-the-mapped-fifo) · [Pre-layout power](#pre-layout-power-files) · [DFT and ATPG rerun](#dft-and-atpg-rerun) · [Innovus import files](#innovus-import-files) · [Floorplan files](#floorplan-files) · [Chip plan and placement files](#chip-plan-and-placement-files) · [Clock tree and timing trials](#clock-tree-and-timing-trials) · [Routing and extraction](#routing-and-extraction) · [Physical verification and release](#physical-verification-and-release)

## College server

**Latest recorded state.** The walkthrough rerun through Step 17 and its release checksums were verified over SSH at 15:05 IST on 6 December 2026. The 3 December baseline release and its checksums were verified at 10:43 IST. Paths are relative to `rtlKGD/`. [logs.txt](logs.txt)

```text
rtlKGD/
├── config/
│   └── design.tcl
├── constraints/
│   ├── fifo16x8.sdc
│   └── fifo16x8_sweep.sdc
├── dft/
│   ├── runs/
│   │   ├── atpg_routed_20261203_01/   Original routed stuck-at patterns and simulation
│   │   ├── atpg_routed_20261203_02/   Final ECO netlist, patterns, STIL, reports and simulations
│   │   ├── atpg_routed_20261206_01/   Step 16 final netlist, SDF, ATPG, and Xcelium results
│   │   ├── atpg_tessent_20261202_01/   Initial stuck-at ATPG baseline (85 patterns)
│   │   ├── atpg_tessent_20261202_02/   Constrained-capture stuck-at ATPG (82 patterns)
│   │   │   ├── inputs/                 Checked scan netlist, typical.v link, scripts, SHA256SUMS
│   │   │   ├── outputs/                Parallel & serial Verilog pattern TBs and STIL
│   │   │   ├── reports/                DRC, chain/cells, 100% coverage, AU/UT, Xcelium sim summaries
│   │   │   └── work/                   Compiled gsclib090_typical.mdt, Tessent & Xcelium logs
│   │   └── atpg_tessent_20261205_01/
│   │       ├── inputs/                 Fresh scan netlist, verified scripts, and model link
│   │       ├── outputs/                82-pattern serial and parallel bundles and STIL
│   │       ├── reports/                ATPG coverage and both simulation results
│   │       └── work/                   LibComp, Tessent, and Xcelium logs and statuses
│   └── scripts/
│       ├── atpg_stuck_at.do
│       ├── build_mdt.do
│       └── fifo_scan.testproc
├── extraction/
│   └── runs/
│       ├── extract_20261203_01/
│       │   ├── db/                     Saved post-route timing views
│       │   ├── inputs/                 QRC and Liberty links, latency settings, Tcl and hashes
│       │   ├── outputs/                Typical, slow and fast SPEFs
│       │   ├── reports/                Extracted timing and fresh SPEF restore evidence
│       │   └── work/                   Innovus and TQuantus logs
│       └── extract_20261206_01/         Step 14 checkpoint, three SPEFs, STA, reload, and resize plan
├── genus.cmd
├── genus.log
├── lec/
│   ├── rtl2syn/
│   ├── runs/
│   │   └── lec_remap_20261205_01/
│   │       ├── cases/                3ns and 2p5ns inputs, .do files, and Conformal logs
│   │       └── reports/              Compare results and netlist fingerprints
│   ├── scripts/
│   │   └── rtl2remap.do
│   └── syn2pnr/
├── pnr/
│   ├── runs/
│   │   ├── baseline/
│   │   │   ├── db/
│   │   │   ├── outputs/
│   │   │   └── reports/
│   │   ├── chip_plan_20261203_01/
│   │   │   ├── db/                     Pin and power-grid checkpoints
│   │   │   ├── inputs/                 Floorplan checkpoint link, Tcl, and checksums
│   │   │   ├── outputs/                Pin-only and chip plan DEFs
│   │   │   ├── reports/                Pin coordinates and power-grid checks
│   │   │   └── work/                   Pin assignment and power planning logs
│   │   ├── chip_plan_20261206_01/
│   │   │   ├── db/                     Verified pin and chip plan checkpoints
│   │   │   ├── inputs/                 Step 8 checkpoint copy, Tcl and checksums
│   │   │   ├── outputs/                Pin and power-grid DEFs
│   │   │   ├── reports/                Pin legality, power checks and checkpoint hashes
│   │   │   └── work/                   Innovus and fresh restore logs
│   │   ├── cts_20261203_01/             Automatic driver selection failed
│   │   ├── cts_20261203_02/
│   │   │   ├── db/                     Reopened 20 ns CTS checkpoint
│   │   │   ├── inputs/                 CTS Tcl and upstream checksums
│   │   │   ├── outputs/                CTS DEF and gate netlist
│   │   │   ├── reports/                Clock tree, timing and geometry qualification
│   │   │   └── work/                   CTS and fresh restore logs
│   │   ├── cts_20261206_01/             Steps 11 and 12 checkpoint, skew, timing and restore
│   │   ├── cts_compare_20261203_01/     Hold guardband trial and first period test
│   │   ├── cts_compare_20261203_02/     Source-latency reload diagnostic
│   │   ├── cts_compare_20261203_03/     Controlled 20 ns reload and 3 ns trial
│   │   ├── floorplan_20261203_01/
│   │   │   ├── db/                     fifo_floorplan.enc and fifo_floorplan.enc.dat/
│   │   │   ├── inputs/                 Import checkpoint link, script, and checksums
│   │   │   ├── outputs/                fifo_floorplan.def with core, die, and rows
│   │   │   ├── reports/                Floorplan checks and verified geometry
│   │   │   └── work/                   Floorplan and fresh restore logs
│   │   ├── floorplan_20261206_01/
│   │   │   ├── db/                     Verified Step 8 floorplan checkpoint
│   │   │   ├── inputs/                 5 December import copy, Tcl and checksums
│   │   │   ├── outputs/                Exported floorplan DEF
│   │   │   ├── reports/                Geometry, scan order, restored timing view and checkpoint hashes
│   │   │   └── work/                   Innovus and fresh restore logs, verification scripts
│   │   ├── innovus_import_20261202_01/  Split LEF load failure and input archive
│   │   ├── innovus_import_20261202_02/
│   │   │   ├── db/                     fifo_import.enc and fifo_import.enc.dat/
│   │   │   ├── inputs/                 ATPG netlist, SDC, SCANDEF, kit links, scripts, and SHA256SUMS
│   │   │   ├── reports/                Library, timing, scan chain, and import verification
│   │   │   └── work/                   Import and checkpoint restore logs
│   │   ├── innovus_import_20261205_01/
│   │   │   ├── db/                     Unplaced fifo_import.enc.dat checkpoint
│   │   │   ├── inputs/                 Fresh ATPG netlist, SDC, SCANDEF, kit, and import Tcl
│   │   │   ├── reports/                Import and fresh-restore checks, scan DEF, and clocks
│   │   │   └── work/                   Innovus import and restore logs
│   │   ├── place_20261203_01/
│   │   │   ├── db/                     fifo_placed.enc and fifo_placed.enc.dat/
│   │   │   ├── inputs/                 Chip plan checkpoint link, placement Tcl, and checksums
│   │   │   ├── outputs/                Placed DEF and Verilog
│   │   │   ├── reports/                Pre-CTS timing, congestion, power, and scan order
│   │   │   └── work/                   Placement and fresh restore logs
│   │   ├── place_20261206_01/
│   │   │   ├── db/                     Verified Step 10 checkpoint for CTS
│   │   │   ├── inputs/                 Chip plan checkpoint copy, Tcl and checksums
│   │   │   ├── outputs/                Placed DEF and Verilog with reordered scan chain
│   │   │   ├── reports/                Pre-CTS timing, placement, scan and power checks
│   │   │   └── work/                   Innovus logs and fresh restore checks
│   │   ├── pnr_preflight_20261202_01/
│   │   │   └── work/
│   │   ├── route_20261203_01/
│   │   │   ├── db/                     Routed checkpoint for physical verification
│   │   │   ├── inputs/                 Routing Tcl and CTS checkpoint hashes
│   │   │   ├── outputs/                Routed DEF and gate netlist
│   │   │   ├── reports/                Geometry and connectivity
│   │   │   └── work/                   Innovus and NanoRoute logs
│   │   ├── route_20261203_02/         Seven driver resizes, incremental route and verified checkpoint
│   │   ├── route_20261206_01/         Step 13 routed checkpoint, DEF, netlist and restore checks
│   │   └── route_20261206_02/         Step 15 max-capacitance repair and incremental route
│   └── scripts/
├── pv/
│   ├── drc/
│   ├── lvs/
│   └── runs/
│       ├── pv_routed_20261203_01/     Initial export and Assura spacing findings
│       ├── pv_routed_20261203_02/     Filler-only repair, LVS and ERC trial
│       ├── pv_routed_20261203_03/
│       │   ├── db/                    Final filled Innovus checkpoint
│       │   ├── inputs/                Scripts, upstream database hashes and kit links
│       │   ├── outputs/               Final GDS and both gate netlists
│       │   ├── reports/               Native geometry and supply and signal connectivity
│       │   └── work/                  DRC, CDL conversion, LVS, ERC and extracted timing
│       └── pv_routed_20261206_01/       Step 15 filled checkpoint, GDS, Assura, and final extracted timing
├── release/
│   ├── fifo16x8_m2_20261203_01/       Checked GDSII, netlists, timing, STIL, reports and SHA256SUMS
│   └── fifo16x8_m2_20261206_01/       Step 17 verified walkthrough release and 21 checksums
├── reports/
├── rtl/
│   └── fifo16x8_m2.v
├── sim/
│   ├── gls/
│   │   ├── gls_postroute_20261203_01/  Routed SDF, reset diagnostic and rerun
│   │   ├── gls_postfill_20261203_01/   Filler-only nominal SDF regression
│   │   ├── gls_postfill_20261203_02/   Final nominal SDF regression on the ECO netlist
│   │   └── gls_syn_20261202_01/
│   │       ├── inputs/                 Checked netlists, SDFs, typical.v, TB copy, SHA256SUMS
│   │       ├── reports/                gls_func_summary.rpt and gls_scan_summary.rpt
│   │       └── work/                   func/ and scan/ SDF-annotated Xcelium runs + VCDs
│   └── rtl/
│       ├── fifo16x8_m2.vcd
│       ├── rtl_selfcheck_20261201/
│       │   ├── fifo16x8_m2_a.vcd
│       │   ├── xcelium.d/
│       │   ├── xrun.history
│       │   └── xrun.log
│       ├── xcelium.d/
│       ├── xrun.history
│       └── xrun.log
├── sta/
│   ├── runs/
│   │   └── sta_sweep_20261205_01/
│   │       ├── inputs/               Sweep Tcl, SDC, and SHA-256 manifests
│   │       ├── cases/                20ns, 3ns, 2p5ns timing and mapped-area cases
│   │       └── reports/              Sweep summary and verification
│   └── scripts/
│       ├── sta_hold_details.tcl
│       └── sta_pre_layout.tcl
├── synth/
│   ├── runs/
│   │   ├── baseline/
│   │   │   ├── outputs/
│   │   │   └── reports/
│   │   ├── dft_preflight_20261202_01/  Initial DFT rule check
│   │   ├── dft_preflight_20261202_02/
│   │   │   ├── inputs/               Checked RTL, SDC, script, and Liberty link
│   │   │   ├── reports/              DFT rules, scan setup, passing and failing registers
│   │   │   └── work/                 Genus logs and exit status
│   │   ├── dft_preflight_20261205_01/
│   │   │   ├── inputs/               Checked RTL, design Tcl, Liberty, and SDC
│   │   │   ├── reports/              DFT rule and register results
│   │   │   └── work/                 Genus logs and status
│   │   ├── power_genus_20261202_01/
│   │   │   ├── inputs/               Checked mapped/scan netlists, SDCs, VCD, Liberty link
│   │   │   ├── outputs/              fifo16x8_m2_mapped.sdf and fifo16x8_m2_scan.sdf
│   │   │   ├── reports/              Default and VCD-driven power reports (func & scan)
│   │   │   └── work/                 Genus/Joules logs
│   │   ├── power_prelayout_20261205_01/
│   │   │   ├── inputs/               Step 2 netlist, SDC, typical Liberty, RTL VCD, and Tcl
│   │   │   ├── reports/              Default and VCD power, design checks, and annotation summary
│   │   │   └── work/                 Genus/Joules logs and exit status
│   │   ├── scan_insert_20261202_01/  Initial scan insertion
│   │   ├── scan_insert_20261202_02/
│   │   │   ├── inputs/               Checked inputs and exact-length Tcl
│   │   │   ├── outputs/              fifo16x8_m2_scan.v
│   │   │   ├── reports/              Chain, scan shift, and equivalence results
│   │   │   └── work/                 Genus, Xcelium, and Conformal evidence
│   │   ├── scan_insert_20261205_01/
│   │   │   ├── inputs/               Verified 20 ns scan-build inputs
│   │   │   ├── outputs/              Scan netlist passed to ATPG
│   │   │   ├── reports/              Scan-chain and verification results
│   │   │   └── work/                 Genus, shift simulation, and Conformal evidence
│   │   ├── scan_pnr_handoff_20261202_01/
│   │   │   ├── inputs/               Verified inputs, staged Tcl, and SHA256SUMS
│   │   │   ├── outputs/              Scan Verilog, functional SDC, and SCANDEF
│   │   │   ├── reports/              Scan-chain and handoff verification reports
│   │   │   └── work/                 Genus logs and exit status
│   │   ├── scan_pnr_handoff_20261205_01/
│   │   │   ├── inputs/               Verified handoff sources and staged Tcl
│   │   │   ├── outputs/              Regenerated scan Verilog, functional SDC, and SCANDEF
│   │   │   ├── reports/              Comparison with the tested netlist and chain
│   │   │   └── work/                 Genus logs and status
│   │   ├── syn_generic_20261205_01/
│   │   │   ├── inputs/               Approved Tcl and upstream input checksums
│   │   │   ├── outputs/              fifo16x8_m2_unmapped.v
│   │   │   ├── reports/              Generic netlist and simulation verification
│   │   │   └── work/                 Genus and Xcelium logs and exit statuses
│   │   ├── syn_map_20261205_01/
│   │   │   ├── inputs/               Approved Tcl and upstream input checksums
│   │   │   ├── outputs/              fifo16x8_m2_mapped.v
│   │   │   ├── reports/              Map-only timing, area, and verification
│   │   │   └── work/                 Genus, Conformal, and Xcelium evidence
│   │   ├── syn_genus_20261202_01/
│   │   │   └── work/                 45 nm preflight
│   │   └── syn_genus_20261202_02/
│   │       ├── inputs/
│   │       │   ├── config/design.tcl
│   │       │   ├── constraints/fifo16x8.sdc
│   │       │   ├── lib/typical.lib    Link to campus 90 nm Liberty
│   │       │   ├── rtl/fifo16x8_m2.v
│   │       │   ├── synth/scripts/synth.tcl
│   │       │   └── SHA256SUMS
│   │       ├── outputs/              Mapped Verilog and SDC
│   │       ├── reports/              Mapped checks, timing, and area
│   │       └── work/
│   │           ├── preflight/        Checked SDC, clocks, timing intent, and elaboration
│   │           └── preflight.console.log
│   └── scripts/
│       ├── dft_preflight.tcl
│       ├── power_and_sdf.tcl
│       ├── power_pre_layout.tcl
│       ├── scan_insert.tcl
│       ├── synth.tcl
│       ├── synth_map_only.tcl
│       ├── synth_timing_sweep.tcl
│       └── synth_unmapped.tcl
└── tb/
    ├── fifo16x8_m2_a_tb.v
    └── fifo16x8_m2_tb.v
```

| Stage | Recorded state |
| --- | --- |
| RTL and testbench | `rtl/fifo16x8_m2.v` unchanged and `tb/fifo16x8_m2_a_tb.v` added; all copies verified by SHA-256 (baseline `tb/fifo16x8_m2_tb.v` preserved) |
| RTL simulation | Self-checking Xcelium PASS (`rtl_selfcheck_20261201`, 1880 ns, VCD + log in `sim/rtl/rtl_selfcheck_20261201/`); 2026-11-30 baseline preserved in `sim/rtl/` |
| Generic synthesis | `syn_generic_20261205_01` exported the unmapped FIFO. Xcelium passed the FIFO reference-model test at 1880 ns. |
| Technology mapping | `syn_map_20261205_01` exported 322 cells after `syn_map`. Conformal matched 156 points and Xcelium passed at 1880 ns. |
| Pre-layout STA and area | At 2.5 ns the fixed netlist missed setup by 0.339 ns. Remapping achieved +0.004 ns and increased cell area by 2.206%. |
| Optimized synthesis baseline | `syn_genus_20261202_02` completed `syn_opt` with 313 cells and zero setup violations. |
| Formal verification | Conformal proved all 156 compare points on the 20 ns Step 2 netlist and on the 3 ns and 2.5 ns remaps. The RTL model checker also passed. |
| DFT preflight | `dft_preflight_20261202_02` recorded 146 passing registers and zero DFT rule violations |
| Scan insertion | `scan_insert_20261202_02` connected one 146-flop chain. Xcelium passed 438 shift clocks and Conformal matched all 156 functional compare points |
| Stuck-at ATPG | `atpg_tessent_20261202_02` (Tessent 2022.4, explicit `scan_en=0` capture) achieved 100.00% test/fault coverage across 4244 faults in 82 patterns; Xcelium passed parallel and serial pattern simulation with 0 errors (`_01` preserved) |
| Step 2 pre-layout power | Joules estimated 204.926 µW with default activity and 178.412 µW with the VCD on the 322-cell netlist at 20 ns. |
| Pre-layout power & SDF GLS | `power_genus_20261202_01` measured 177.46 uW (functional VCD) and 180.24 uW (scan-disabled VCD, +1.57%) and exported SDFs. `gls_syn_20261202_01` passed SDF-annotated Xcelium GLS for both mapped (2370 timing checks) and scan-disabled (2482 timing checks) netlists at 1880 ns with 0 violations |
| Post-scan handoff | `scan_pnr_handoff_20261202_01` exported the 20 ns functional SDC with `scan_en=0` and a SCANDEF with one chain and 146 floating flops. The regenerated HDL and ordered scan trace match the ATPG input apart from the HDL timestamp comment |
| Innovus import | `innovus_import_20261202_02` loaded 448 cells, a 20 ns functional view, and one 146-flop scan chain. The saved checkpoint reopened with every cell unplaced |
| Floorplan | `floorplan_20261203_01` reopened with a 101.50 × 96.57 µm core, 37 rows, 54.92% row utilization, and all 448 cells unplaced |
| Walkthrough Step 8 | `floorplan_20261206_01` restored the 5 December import and reproduced the core dimensions and row utilization. Fresh restore preserved the 20 ns functional view and the 146-member scan order. |
| Chip planning | `chip_plan_20261203_01` has 25 legal signal pins, two supply pins, and 38 `Metal1` rail connections. Power geometry and connectivity passed |
| Placement | `place_20261203_01` reopened with 452 legal placed cells, zero routing overflow, and +16.868 ns pre-CTS setup slack. One 146-flop scan chain was traced in its new order |
| Walkthrough Step 9 | `chip_plan_20261206_01` restored all 25 fixed signal pins. Both supply rings and all 38 row rails passed native special-net connectivity and DRC. |
| Walkthrough Step 10 | `place_20261206_01` reopened with all 452 cells placed. Pre-CTS setup at 20 ns reported +16.868 ns WNS and zero violations. The placed netlist and DEF agree on the reordered 146-flop chain. |
| CTS | `cts_20261203_02` reopened with 454 placed cells and all 146 clock sinks. Setup and hold passed at 20 ns. The clock geometry check reported 148 markers |
| Timing trials | The 3 ns trial had 55 setup violations. The 20 ns hold guardband trial went from 195 hold violations to zero after adding 146 delay cells and buffers |
| Routing | `route_20261203_01` routed all 468 regular nets, cleared the CTS clock geometry findings, and passed native geometry and connectivity after restore |
| Extracted timing | `extract_20261203_01` exported SPEFs and reproduced +15.426 ns setup and +0.056 ns hold WNS in a fresh Innovus session |
| Final physical verification | `pv_routed_20261203_03` passed Assura DRC, LVS, and seven ERC checks after filling and the seven-driver capacitance repair |
| Final timing and simulation | Re-extraction verified +15.613 ns setup and +0.056 ns hold WNS with zero timing violations. Final SDF GLS, serial ATPG and parallel ATPG passed |
| GDSII release | `release/fifo16x8_m2_20261203_01/` contains the verified GDSII, netlists, timing files, STIL and reports |

## Synthesis file locations

The 90 nm Genus preflight used `synth/runs/syn_genus_20261202_02/`. Its staged RTL matches the passing Xcelium run. The earlier 45 nm preflight is in `syn_genus_20261202_01/`. The Genus help probe from that session also generated `genus.cmd` and `genus.log` at the project root.

| Server path | Contents |
| --- | --- |
| `config/design.tcl` | Top module, FIFO dimensions, 20 ns clock target, and selected 90 nm Liberty checksum |
| `constraints/fifo16x8.sdc` | Clock and provisional input and output timing, input slew, output load, and reset release assumptions |
| `synth/scripts/synth.tcl` | Genus elaboration, timing checks, synthesis, mapping, and exports |
| `synth/scripts/synth_unmapped.tcl` | Approved Genus driver through generic synthesis and Verilog export |
| `synth/runs/syn_generic_20261205_01/` | `outputs/fifo16x8_m2_unmapped.v`, `reports/generic_verification.txt`, and the Genus and Xcelium run evidence |
| `synth/scripts/synth_map_only.tcl` | Approved Genus driver through technology mapping and Verilog export |
| `synth/runs/syn_map_20261205_01/` | `outputs/fifo16x8_m2_mapped.v`, `reports/map_verification.txt`, pre-layout timing and area, and Conformal and Xcelium evidence |
| `synth/runs/syn_genus_20261202_02/inputs/` | Verified input copies, the 90 nm Liberty link, and checksums |
| `synth/runs/syn_genus_20261202_02/work/` | Genus logs, checked SDC, and preflight reports |
| `synth/runs/syn_genus_20261202_02/reports/` | Mapped timing, area, and design checks |
| `synth/runs/syn_genus_20261202_02/outputs/` | `fifo16x8_m2_mapped.v` and `fifo16x8_m2_mapped.sdc` |
| `synth/scripts/dft_preflight.tcl` | FIFO DFT test controls, rule checking, and register reports |
| `synth/runs/dft_preflight_20261202_02/reports/` | `dft_rules.rpt`, `scan_setup.rpt`, `scan_pass.rpt`, and `scan_fail.rpt` |
| `synth/scripts/scan_insert.tcl` | Scan mapping, one-chain stitching, and the 146-flop length check |
| `synth/runs/scan_insert_20261202_02/outputs/` | Scan-inserted FIFO netlist `fifo16x8_m2_scan.v` |
| `synth/runs/scan_insert_20261202_02/reports/` | `scan_summary.rpt`, `scan_chain.rpt`, `scan_shift.rpt`, and `scan_equivalence.rpt` |
| `synth/runs/scan_pnr_handoff_20261202_01/inputs/synth/scripts/` | `scan_insert.tcl` with the call to `scan_pnr_handoff.tcl`, the export script |
| `synth/runs/scan_pnr_handoff_20261202_01/outputs/` | `fifo16x8_m2_scan.v`, `fifo16x8_m2_scan.sdc`, and `fifo16x8_m2_scan.scandef` |
| `synth/runs/scan_pnr_handoff_20261202_01/reports/` | `handoff_verification.txt`, scan order, and Genus design checks |
| `dft/scripts/` | `build_mdt.do`, `fifo_scan.testproc`, and `atpg_stuck_at.do` |
| `dft/runs/atpg_tessent_20261202_02/outputs/` | Parallel and serial Verilog pattern TBs and `fifo16x8_m2_stuck.stil` |
| `dft/runs/atpg_tessent_20261202_02/reports/` | `drc_summary.rpt`, `scan_chains.rpt`, `scan_cells.rpt`, `atpg_statistics.rpt`, `faults_au.rpt`, `faults_ut.rpt`, `faults_all.rpt`, `atpg_sim_parallel.rpt`, and `atpg_sim_serial.rpt` |

## Saved 90 nm synthesis command

The mapped baseline used this command from the college server project root in Bash.

```bash
cd synth/runs/syn_genus_20261202_02/work &&
    (cd ../inputs && sha256sum -c SHA256SUMS) &&
    env FIFO_PREFLIGHT=0 /bin/csh -f -c 'source ~/cshrc_cad; genus -abort_on_error -batch -no_gui -disable_user_startup -log genus -files ../inputs/synth/scripts/synth.tcl'
```

The saved Genus output contains `FIFO_SYNTHESIS_COMPLETE`. The mapped reports record the design checks, timing intent, timing, and area.

## Pre-layout STA and area sweep

Tempus checked the Step 2 netlist at three periods. Genus remapped the same RTL with each period using the same typical Liberty, and Tempus rechecked each remap. Paths in the table are relative to `rtlKGD/` unless prefixed with `cases/` or `reports/`, which are under the sweep run.

| Server path | Contents |
| --- | --- |
| `constraints/fifo16x8_sweep.sdc` | Shared clock, I/O delay, input slew, and output load for all three periods |
| `sta/scripts/sta_pre_layout.tcl` and `sta/scripts/sta_hold_details.tcl` | Tempus pre-layout timing and separate register hold and reset removal checks |
| `synth/scripts/synth_timing_sweep.tcl` | Genus remap driver through `syn_map` |
| `sta/runs/sta_sweep_20261205_01/inputs/` | Copies of all four scripts and input SHA-256 manifests |
| `cases/{20ns,3ns,2p5ns}/remap/` | `area.rpt`, `qor.rpt`, mapped Verilog and Genus logs |
| `cases/{20ns,3ns,2p5ns}/{fixed_sta,remapped_sta}/` | Tempus clocks, timing checks, setup, early paths, and console logs. `hold_details/` holds the register hold and reset removal reports. |
| `reports/sweep_summary.tsv` and `reports/sweep_verification.txt` | Verified timing, area, and evidence for all cases |

## Formal equivalence of the mapped FIFO

The 20 ns comparison is archived in the Step 2 mapping run. Conformal compared the 3 ns and 2.5 ns remaps with the same golden FIFO RTL and typical Liberty. Each netlist proved all 156 compare points.

| Server path | Contents |
| --- | --- |
| `lec/scripts/rtl2remap.do` | Conformal commands for both remaps |
| `lec/runs/lec_remap_20261205_01/cases/{3ns,2p5ns}/inputs/` | Golden and revised Verilog, typical Liberty link, and SHA-256 manifest |
| `lec/runs/lec_remap_20261205_01/cases/{3ns,2p5ns}/work/` | Staged .do, Conformal log, and exit status |
| `lec/runs/lec_remap_20261205_01/reports/lec_verification.txt` | Verified compare counts and netlist fingerprints |

## Pre-layout power files

The power run uses the 322-cell Step 2 netlist with the 20 ns SDC, gsclib090 typical Liberty, and the 1,880 ns RTL simulation VCD.

| Server path | Contents |
| --- | --- |
| `synth/scripts/power_pre_layout.tcl` | Genus/Joules driver for default activity and VCD activity |
| `synth/runs/power_prelayout_20261205_01/inputs/` | Netlist, Liberty link, SDC, VCD, driver, and SHA-256 manifest |
| `synth/runs/power_prelayout_20261205_01/reports/` | `design_checks.rpt`, `power_default.rpt`, `power_vcd.rpt`, and `power_verification.txt` |
| `synth/runs/power_prelayout_20261205_01/work/` | Genus/Joules log with VCD annotation counts and exit status |

## DFT and ATPG rerun

The 5 December walkthrough rerun followed the 20 ns functional flow. All source RTL, scripts, and kit links were checked before execution.

| Server run | Evidence |
| --- | --- |
| `synth/runs/dft_preflight_20261205_01/` | `reports/dft_preflight_verification.txt` records 146 passing registers and zero DFT rule violations. |
| `synth/runs/scan_insert_20261205_01/` | `outputs/fifo16x8_m2_scan.v` and `reports/scan_verification.txt` record the one 146-flop chain, 438 shift clocks, and 156 functional compare points. |
| `dft/runs/atpg_tessent_20261205_01/` | `reports/atpg_verification.txt` records 100.00% fault coverage for 4244 faults and passing serial and parallel Xcelium simulations. |
| `synth/runs/scan_pnr_handoff_20261205_01/` | `outputs/` contains the functional SDC and SCANDEF. `reports/handoff_verification.txt` compares the regenerated netlist with the ATPG input. |

## Innovus import files

The walkthrough rerun is `pnr/runs/innovus_import_20261205_01/`. Innovus loaded the exact ATPG-tested scan netlist and combined 90 nm LEF. All 448 cells reopened unplaced. The earlier implementation used `pnr/runs/innovus_import_20261202_02/`.

| Run path | Contents |
| --- | --- |
| `inputs/pnr/scripts/` | Staged copies of [innovus_import.tcl](../../rtlKGD/pnr/scripts/innovus_import.tcl) and [import_mmmc.tcl](../../rtlKGD/pnr/scripts/import_mmmc.tcl) |
| `reports/import_verification.txt` | Netlist, timing, ordered scan-member comparison, and checkpoint restore |
| `reports/{imported_scan,restored_scan}.def` | Exported and freshly restored scan metadata, checked against Genus and Tessent |
| `db/fifo_import.enc.dat/` | Saved checkpoint to restore with top `fifo16x8_m2` |
| `work/innovus.console.log` and `work/restore.console.log` | Import and fresh restore logs |

## Floorplan files

The verified run is `pnr/runs/floorplan_20261203_01/`. It uses the saved Innovus import and the `gsclib090site` row site. The 6.00 µm trial core-to-die margins became 6.09 µm after Innovus fit the floorplan to the grid.

| Run path | Contents |
| --- | --- |
| `inputs/pnr/scripts/floorplan.tcl` | Staged copy of [floorplan.tcl](../../rtlKGD/pnr/scripts/floorplan.tcl) |
| `outputs/fifo_floorplan.def` | Core and die boxes, rows, and tracks |
| `reports/floorplan_checks.rpt` and `reports/floorplan_verification.txt` | Native checks, estimated and actual dimensions, and checkpoint comparison |
| `db/fifo_floorplan.enc.dat/` | Saved floorplan checkpoint for `fifo16x8_m2` |

The Step 8 rerun `pnr/runs/floorplan_20261206_01/` uses the verified
5 December import. The 6 December fresh restore reported a 101.50 × 96.57 µm
core, 54.9189% utilization and all 448 cells unplaced. Step 9 used this
checkpoint for signal pin assignment. [logs.txt](logs.txt)

| Run path | Contents |
| --- | --- |
| `inputs/UPSTREAM_DB_SHA256SUMS` and `inputs/SHA256SUMS` | Verified import checkpoint copy and the reviewed [floorplan Tcl](../../rtlKGD/pnr/scripts/floorplan.tcl) |
| `outputs/fifo_floorplan.def` | Core, die, row sites and tracks |
| `reports/floorplan_verification.txt` | Measured geometry, manufacturing-grid checks, clock and scan order |
| `reports/OUTPUT_DB_SHA256SUMS` | Verified hashes for the 23 saved checkpoint files |
| `db/fifo_floorplan.enc.dat/` | Saved Step 8 checkpoint for the Step 9 pin assignment |

## Chip plan and placement files

| Server path | Contents |
| --- | --- |
| `pnr/runs/chip_plan_20261203_01/inputs/pnr/scripts/` | Staged [pin_assignment.tcl](../../rtlKGD/pnr/scripts/pin_assignment.tcl) and [power_grid.tcl](../../rtlKGD/pnr/scripts/power_grid.tcl) |
| `pnr/runs/chip_plan_20261203_01/db/` | `fifo_pins.enc.dat/` and `fifo_chip_plan.enc.dat/` |
| `pnr/runs/chip_plan_20261203_01/reports/` | Signal pin coordinates, power connectivity, DRC, and `chip_plan_verification.txt` |
| `pnr/runs/place_20261203_01/inputs/pnr/scripts/placement.tcl` | Staged [placement.tcl](../../rtlKGD/pnr/scripts/placement.tcl) |
| `pnr/runs/place_20261203_01/outputs/` | `fifo_placed.def` and `fifo16x8_m2_placed.v` |
| `pnr/runs/place_20261203_01/reports/` | Pre-CTS timing reports, power checks, and `placement_verification.txt` with the scan order comparison |
| `pnr/runs/place_20261203_01/db/fifo_placed.enc.dat/` | Verified checkpoint for CTS |

The 6 December runs use the verified Step 8 floorplan and rerun the
reviewed Tcl scripts. The saved pre-CTS database reopened with all 452
cells placed and passed 26 checkpoint hashes.

| Server path | Contents |
| --- | --- |
| `pnr/runs/chip_plan_20261206_01/inputs/pnr/scripts/` | Staged [pin_assignment.tcl](../../rtlKGD/pnr/scripts/pin_assignment.tcl) and [power_grid.tcl](../../rtlKGD/pnr/scripts/power_grid.tcl) |
| `pnr/runs/chip_plan_20261206_01/db/` | Step 9a `fifo_pins.enc.dat/` and Step 9b `fifo_chip_plan.enc.dat/` |
| `pnr/runs/chip_plan_20261206_01/reports/` | `pin_verification.txt`, `chip_plan_verification.txt`, and checkpoint hashes |
| `pnr/runs/place_20261206_01/inputs/pnr/scripts/placement.tcl` | Staged [placement.tcl](../../rtlKGD/pnr/scripts/placement.tcl) |
| `pnr/runs/place_20261206_01/outputs/` | `fifo_placed.def` and `fifo16x8_m2_placed.v` |
| `pnr/runs/place_20261206_01/reports/` | `placement_verification.txt`, `restored_placed.def`, pre-CTS timing, congestion, power, and checkpoint checks |
| `pnr/runs/place_20261206_01/db/fifo_placed.enc.dat/` | Verified Step 10 checkpoint for CTS |

## Clock tree and timing trials

| Server path | Contents |
| --- | --- |
| `pnr/runs/cts_20261203_02/inputs/pnr/scripts/` | Staged [cts.tcl](../../rtlKGD/pnr/scripts/cts.tcl) with explicit 90 nm clock cells |
| `pnr/runs/cts_20261203_02/db/fifo_cts.enc.dat/` | Verified 20 ns clock-tree checkpoint for further physical work |
| `pnr/runs/cts_20261203_02/reports/` | `cts_verification.txt`, clock tree and skew reports, post-CTS timing and fresh-restore checks |
| `pnr/runs/cts_compare_20261203_01/reports/hold_guardband/` | Timing before and after hold repair at 20 ns with 250 ps hold uncertainty |
| `pnr/runs/cts_compare_20261203_01/db/fifo_hold_trial.enc.dat/` | 600-cell hold repair trial checkpoint |
| `pnr/runs/cts_compare_20261203_03/inputs/` | Compensated 20 ns and 3 ns SDCs and the staged [cts_timing_trial.tcl](../../rtlKGD/pnr/scripts/cts_timing_trial.tcl) |
| `pnr/runs/cts_compare_20261203_03/reports/` | `cts_timing_comparison.txt` and controlled period comparison |
| `pnr/runs/cts_20261206_01/` | Steps 11 and 12. Staged [cts_11_12.tcl](../../rtlKGD/pnr/scripts/cts_11_12.tcl), `db/fifo_cts.enc.dat/`, and `reports/cts_verification.txt` with the restored timing and clock checks |

## Routing and extraction

| Server path | Contents |
| --- | --- |
| `pnr/runs/route_20261203_01/inputs/pnr/scripts/` | Staged [route_signals.tcl](../../rtlKGD/pnr/scripts/route_signals.tcl) |
| `pnr/runs/route_20261203_01/reports/` | `routing_verification.txt`, before and after clock geometry, and native geometry and connectivity |
| `pnr/runs/route_20261203_01/outputs/` | `fifo_routed.def` and `fifo16x8_m2_routed.v` |
| `pnr/runs/route_20261203_01/db/fifo_routed.enc.dat/` | Verified routed layout |
| `extraction/runs/extract_20261203_01/inputs/extraction/scripts/` | Staged [postroute_extract.tcl](../../rtlKGD/extraction/scripts/postroute_extract.tcl) |
| `extraction/runs/extract_20261203_01/outputs/` | `fifo16x8_m2_typical.spef`, `fifo16x8_m2_slow.spef` and `fifo16x8_m2_fast.spef` |
| `extraction/runs/extract_20261203_01/reports/` | `postroute_verification.txt`, extracted setup and hold, and fresh SPEF restore results |
| `extraction/runs/extract_20261203_01/db/fifo_extracted.enc.dat/` | Saved post-route views for timing with reloaded SPEFs |
| `pnr/runs/route_20261206_01/` | Step 13. Staged [route_13.tcl](../../rtlKGD/pnr/scripts/route_13.tcl), `fifo_routed.enc.dat/`, routed DEF and Verilog, and `reports/routing_verification.txt` |
| `extraction/runs/extract_20261206_01/` | Step 14. Staged [extract_sta_14.tcl](../../rtlKGD/extraction/scripts/extract_sta_14.tcl), three SPEFs, `reports/postroute_verification.txt` and `reports/resize_plan.txt` |

## Physical verification and release

| Server path | Contents |
| --- | --- |
| `pnr/runs/route_20261203_02/` | Staged [route_cap_eco.tcl](../../rtlKGD/pnr/scripts/route_cap_eco.tcl), original capacitance violations, final route and native checks |
| `pv/runs/pv_routed_20261203_03/inputs/pv/scripts/` | Staged [signoff_export.tcl](../../rtlKGD/pv/scripts/signoff_export.tcl), [postfill_timing.tcl](../../rtlKGD/pv/scripts/postfill_timing.tcl), and [erc_checks.rul](../../rtlKGD/pv/scripts/erc_checks.rul) |
| `pv/runs/pv_routed_20261203_03/work/` | `drc/` geometry report, `cdl/` reference conversion, `lvs_erc/` comparison and electrical rule reports, and `timing/` SPEFs, SDFs, setup, hold and coverage |
| `dft/runs/atpg_routed_20261203_02/` | Final stuck-at fault statistics, chain order, STIL, and serial and parallel pattern simulations |
| `sim/gls/gls_postfill_20261203_02/` | Final typical SDF, verification testbench copy, Xcelium logs and waveform |
| `release/fifo16x8_m2_20261203_01/` | Checked GDSII and package contents with verification summaries in `reports/` |

The [3 December signoff report](../../reports/fifo16x8-signoff.md) records the baseline closure changes and final measurements.

| 6 December walkthrough path | Contents |
| --- | --- |
| `pnr/runs/route_20261206_02/` | Staged [resize_15.tcl](../../rtlKGD/pnr/scripts/resize_15.tcl), the new driver-capacitance report, `fifo_eco.enc.dat/` and `reports/eco_verification.txt` |
| `pv/runs/pv_routed_20261206_01/` | Staged [fill_stream_15.tcl](../../rtlKGD/pv/scripts/fill_stream_15.tcl), [assura_15.tcl](../../rtlKGD/pv/scripts/assura_15.tcl), [postfill_sta_15.tcl](../../rtlKGD/pv/scripts/postfill_sta_15.tcl), GDSII and Verilog, `reports/physical_verification.txt`, and final SPEFs and SDFs in `work/timing/outputs/` |
| `dft/runs/atpg_routed_20261206_01/` | Staged [atpg_16.do](../../rtlKGD/dft/scripts/atpg_16.do), [xcelium_16.tcl](../../rtlKGD/sim/scripts/xcelium_16.tcl) with escaped-net normalization, pattern sidecars, STIL, and `reports/simulation_verification.txt` |
| `release/fifo16x8_m2_20261206_01/` | Built with [release_17.tcl](../../rtlKGD/release/scripts/release_17.tcl); final `fifo16x8_m2.gds`, Verilog and CDL, SPEFs and SDFs, STIL, reports and `SHA256SUMS` |

## Local workspace and GitHub

The [project index](../../README.md) links to the guides, design sources, engineering summaries and college submissions. The local reorganization on 12 December 2026 preserved the server paths and the date of the last server observation.

| Local folder | Contents |
| --- | --- |
| [rtlKGD/](../../rtlKGD/) | RTL, testbench, settings, constraints and stage scripts. A path such as `synth/scripts/synth.tcl` in the server tree maps to [rtlKGD/synth/scripts/synth.tcl](../../rtlKGD/synth/scripts/synth.tcl) here. |
| [docs/](../) | [Guides](../guides/), [project records](./) and [planning notes](../planning/) |
| [reports/](../../reports/) | Signoff results and clock tree comparisons |
| [PVL395/](../../PVL395/) | [Interim submission](../../PVL395/interim/), [final submission folder](../../PVL395/final/), [templates](../../PVL395/templates/) and [report standards](../../PVL395/standards.txt) |
| `exports/` | Local copies of selected evidence, grouped by stage under `runs/`, plus `screenshots/` and `export-manifest.txt` |
| `.local/` | Private access notes and original server records |

The last two folders stay outside Git. Earlier [log entries](logs.txt) use the original export paths. To find `exports/<run_id>/` today, use `exports/runs/<stage>/<run_id>/`. The run ID and files within each run stay the same.

| Stage | Exported run names beginning with |
| --- | --- |
| `sim` | `rtl_`, `gls_` |
| `synth` | `syn_`, `power_genus_`, `scan_` |
| `dft` | `atpg_` |
| `pnr` | `innovus_import_`, `floorplan_`, `chip_plan_`, `place_`, `cts_`, `route_`, `power_stage_` |
| `extraction` | `extract_` |
| `pv` | `pv_` |
| `release` | `release_` |

When a server path changes, update this tree and the evidence entry in [logs.txt](logs.txt). Update the snapshot timestamp from the server observation and commit the notes together. [rules.txt](../../rules.txt)
