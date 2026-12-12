# FIFO 16×8 (`fifo16x8_m2`) — RTL-to-GDSII Handy Command Runbook

End-to-end MobaXterm command guide for the latest verified **5–6 December 2026** 90 nm walkthrough flow (`gsclib090`, 20 ns functional clock, `fifo16x8_m2`), covering RTL simulation through final GDSII release packaging. Every command runs inside a fresh practice folder (`r1`, `g1`, `t1`, `s1`, `f1`, …) copied from the verified reference run so the official `*_2026120*` directories remain untouched.

All commands, scripts, inputs, outputs, and reference numbers come from [logs.txt](../records/logs.txt), [directory-structure.md](../records/directory-structure.md), and the scripts from commit `6f0d890`. The [local engineering tree](../../rtlKGD/) follows the server layout. The commands below use server paths.

## Contents

- [Before you start](#before-you-start)
- [Flow overview](#flow-overview)
- [Master step table](#master-step-table)
- [Step 0: RTL simulation](#step-0-rtl-simulation)
- [Step 1: Generic synthesis](#step-1-generic-synthesis)
- [Step 2: Technology mapping](#step-2-technology-mapping)
- [Bonus: Combined optimized synthesis baseline](#bonus-combined-optimized-synthesis-baseline)
- [Step 3: Pre-layout STA and area sweep](#step-3-pre-layout-sta-and-area-sweep)
- [Step 4: Formal equivalence (LEC)](#step-4-formal-equivalence-lec)
- [Step 5: Pre-layout power estimation](#step-5-pre-layout-power-estimation)
- [Step 6a: DFT preflight](#step-6a-dft-preflight)
- [Step 6b: Scan chain insertion](#step-6b-scan-chain-insertion)
- [Step 6c: Pre-layout stuck-at ATPG](#step-6c-pre-layout-stuck-at-atpg)
- [Step 6d: Genus-to-Innovus handoff](#step-6d-genus-to-innovus-handoff)
- [Step 7: Innovus design import](#step-7-innovus-design-import)
- [Step 8: Floorplanning](#step-8-floorplanning)
- [Step 9a: Signal pin assignment](#step-9a-signal-pin-assignment)
- [Step 9b: Power ring and rail grid](#step-9b-power-ring-and-rail-grid)
- [Step 10: Standard-cell placement](#step-10-standard-cell-placement)
- [Steps 11 and 12: Clock tree synthesis and post-CTS timing](#steps-11-and-12-clock-tree-synthesis-and-post-cts-timing)
- [Step 13: Global and detailed routing](#step-13-global-and-detailed-routing)
- [Step 14: Parasitic extraction and post-route STA](#step-14-parasitic-extraction-and-post-route-sta)
- [Step 15a: Driver-sizing ECO](#step-15a-driver-sizing-eco)
- [Step 15b: Filler insertion and GDSII stream-out](#step-15b-filler-insertion-and-gdsii-stream-out)
- [Step 15c: Assura DRC, LVS, and ERC](#step-15c-assura-drc-lvs-and-erc)
- [Step 15d: Post-fill extraction, STA, and SDF export](#step-15d-post-fill-extraction-sta-and-sdf-export)
- [Step 16: Final ATPG and gate-level simulation](#step-16-final-atpg-and-gate-level-simulation)
- [Step 17: GDSII release packaging](#step-17-gdsii-release-packaging)
- [Troubleshooting quick reference](#troubleshooting-quick-reference)
- [Cleaning up practice folders](#cleaning-up-practice-folders)

---

## Before you start

Start each practice step in Bash unless it says to stay in the current C-shell. Use the [Word guide](simulation-to-gdsii-guide.docx) for the saved GUI runs and this runbook for practice folders.

**Copy one command at a time.** Run the Bash setup first. Enter `csh` on its own and wait for the C-shell prompt before copying the `source` line. After the tool returns to C-shell, type `exit` to get back to Bash before the next Bash block. If you are already in Bash, skip `exit`.

1. **Always check where you are before running a tool.**
   ```bash
   pwd
   echo $DISPLAY
   ```
   - Compare the output of `pwd` with the practice path in the [step table](#master-step-table). Most stages use `work/`. Step 0 uses `sim/rtl/r1/` and the timing sweep uses a separate folder for each case.
   - For GUI sessions, `echo $DISPLAY` should print something like `localhost:10.0`. If blank, enable X11 forwarding in MobaXterm session settings and reconnect.
2. **Never mix Cadence and Mentor shells.**
   - Cadence tools (`xrun`, `genus`, `tempus`, `lec`, `innovus`, `assura`, `v2cdl`): `csh` → `source ~/cshrc_cad`.
   - Siemens/Mentor tools (`libcomp`, `tessent`): `csh` → `source ~/cshrc_mentor`.
   - When switching between them, run `exit` to return to plain `bash` first, then open a fresh `csh` and source the other setup file.
3. **Watch which prompt you are sitting at.**
   - `[student@... work]$` or `%` → Linux shell (`bash` / `csh`). Run `genus`, `innovus`, `xrun`, `ls`, `cp` here.
   - `genus:` or `@genus:root: >` → inside Genus. Type `exit` to return to Linux.
   - `innovus 1>` → inside Innovus. Type `exit` to return to Linux.
   - `SETUP>` or `ANALYSIS>` → inside LibComp or Tessent. Type `exit -discard` or `exit -force` to return to Linux.
4. **Keep the official baseline read-only.** Do not edit `rtl/fifo16x8_m2.v`, `tb/`, or any `*_2026120*` run folder. Practice folders use short names (`r1`, `g1`, `f1`, …) at the **exact same folder depth** so relative paths (`../inputs/...`) stay valid.

> [!TIP]
> **Two ways to practice:** Most steps copy `inputs/` from a verified reference run so you can practice them independently. Steps 9b, 15c and 15d continue in an existing practice folder. If you want to chain **your own** output into the next step instead, replace the upstream file or checkpoint inside `../inputs/` with the one your previous practice run produced.

> [!NOTE]
> **Minimum straight-through RTL-to-GDSII path:** Steps 1–5 are pre-layout exploration and analysis steps. Because [scan_insert.tcl](../../rtlKGD/synth/scripts/scan_insert.tcl) synthesizes directly from RTL, the minimum chain to produce the final GDSII is **Step 0 → Step 6a–6d → Steps 7–17** (19 `.tcl` files).

---

## Flow overview

```mermaid
flowchart TD
    S0["Step 0: RTL Simulation (Xcelium)"]
    S1["Step 1: Generic Synth (Genus)"]
    S2["Step 2: Tech Mapping (Genus)"]
    S3["Step 3: STA & Area Sweep (Genus + Tempus)"]
    S4["Step 4: Formal LEC (Conformal)"]
    S5["Step 5: Pre-Layout Power (Genus/Joules)"]
    S6A["Step 6a: DFT Preflight (Genus)"]
    S6B["Step 6b: Scan Insertion (Genus)"]
    S6C["Step 6c: Pre-Layout ATPG (LibComp + Tessent + Xcelium)"]
    S6D["Step 6d: P&R Handoff (SDC + SCANDEF)"]
    S7["Step 7: Innovus Import"]
    S8["Step 8: Floorplan"]
    S9["Step 9a-9b: Pins & Power Grid"]
    S10["Step 10: Placement"]
    S11["Steps 11-12: CTS & Post-CTS STA"]
    S13["Step 13: Routing (NanoRoute)"]
    S14["Step 14: Extraction & Post-Route STA (TQuantus)"]
    S15A["Step 15a: 7-Driver Cap ECO"]
    S15B["Step 15b: Filler & GDSII Stream-Out"]
    S15C["Step 15c: Assura DRC / LVS / ERC"]
    S15D["Step 15d: Post-Fill STA & SDF"]
    S16["Step 16: Final ATPG & GLS (Tessent + Xcelium)"]
    S17["Step 17: Release Package & SHA256SUMS"]

    S0 --> S1 --> S2 --> S3 --> S4
    S2 --> S5
    S0 --> S5
    S0 --> S6A --> S6B --> S6C
    S6B --> S6D --> S7
    S7 --> S8 --> S9 --> S10 --> S11 --> S13 --> S14 --> S15A --> S15B
    S15B --> S15C
    S15B --> S15D
    S15D --> S16
    S15C --> S17
    S16 --> S17
```

---

## Master step table

Latest walkthrough uses **25 `.tcl` files** + **8 companion files** (`4 .do`, `2 .sdc`, `1 .testproc`, `1 .rul`).

| Step | Stage | Practice dir | Shell setup | Tool | Driver file(s) | Key verified result |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | RTL sim | `sim/rtl/r1` | `cshrc_cad` | `xrun` | *(CLI only)* | PASS at 1880 ns, VCD written |
| 1 | Generic synth | `synth/runs/g1` | `cshrc_cad` | `genus` | [synth_unmapped.tcl](../../rtlKGD/synth/scripts/synth_unmapped.tcl) | 523 internal / 544 exported primitives, 146 flops |
| 2 | Tech mapping | `synth/runs/m1` | `cshrc_cad` | `genus` | [synth_map_only.tcl](../../rtlKGD/synth/scripts/synth_map_only.tcl) | 322 cells, 4426.351 µm², +17.160 ns slack |
| *Bonus* | *Combined baseline* | `synth/runs/t1` | `cshrc_cad` | `genus` | [synth.tcl](../../rtlKGD/synth/scripts/synth.tcl) | 313 cells after `syn_opt`, 0 violations |
| 3 | STA & area sweep | `sta/runs/sw1` | `cshrc_cad` | `genus`, `tempus` | [synth_timing_sweep.tcl](../../rtlKGD/synth/scripts/synth_timing_sweep.tcl), [sta_pre_layout.tcl](../../rtlKGD/sta/scripts/sta_pre_layout.tcl), [sta_hold_details.tcl](../../rtlKGD/sta/scripts/sta_hold_details.tcl) | Fixed 2.5 ns: −0.339 ns; remap: +0.004 ns |
| 4 | Formal LEC | `lec/runs/l1` | `cshrc_cad` | `lec` | [rtl2remap.do](../../rtlKGD/lec/scripts/rtl2remap.do) | 156/156 equivalent (3 ns & 2.5 ns) |
| 5 | Pre-layout power | `synth/runs/pw1` | `cshrc_cad` | `genus` (Joules) | [power_pre_layout.tcl](../../rtlKGD/synth/scripts/power_pre_layout.tcl) | 204.926 µW default / 178.412 µW VCD |
| 6a | DFT preflight | `synth/runs/df1` | `cshrc_cad` | `genus` | [dft_preflight.tcl](../../rtlKGD/synth/scripts/dft_preflight.tcl) | 146/146 flops pass, 0 rule violations |
| 6b | Scan insertion | `synth/runs/s1` | `cshrc_cad` | `genus` | [scan_insert.tcl](../../rtlKGD/synth/scripts/scan_insert.tcl) | 448 cells, 1 chain (146 flops), 5383.073 µm² |
| 6c | Pre-layout ATPG | `dft/runs/a1` | `cshrc_mentor` | `libcomp`, `tessent` | [build_mdt.do](../../rtlKGD/dft/scripts/build_mdt.do), [atpg_stuck_at.do](../../rtlKGD/dft/scripts/atpg_stuck_at.do), [fifo_scan.testproc](../../rtlKGD/dft/scripts/fifo_scan.testproc) | 483 models; 100.00% cov (4244 faults, 82 pats) |
| 6d | P&R handoff | `synth/runs/h1` | `cshrc_cad` | `genus` | staged `scan_insert.tcl` + [scan_pnr_handoff.tcl](../../rtlKGD/synth/scripts/scan_pnr_handoff.tcl) | Scan `.v`, functional `.sdc` (`scan_en=0`), `.scandef` |
| 7 | Innovus import | `pnr/runs/i1` | `cshrc_cad` | `innovus` | [innovus_import.tcl](../../rtlKGD/pnr/scripts/innovus_import.tcl), [import_mmmc.tcl](../../rtlKGD/pnr/scripts/import_mmmc.tcl) | 448 unplaced cells, 27 masters, 25 ports |
| 8 | Floorplanning | `pnr/runs/f1` | `cshrc_cad` | `innovus` | [floorplan.tcl](../../rtlKGD/pnr/scripts/floorplan.tcl) | Core 101.50×96.57 µm, 37 rows, 54.92% util |
| 9a | Pin assignment | `pnr/runs/cp1` | `cshrc_cad` | `innovus` | [pin_assignment.tcl](../../rtlKGD/pnr/scripts/pin_assignment.tcl) | 25 fixed pins (M3 left/right, M2 top/bottom) |
| 9b | Power grid | `pnr/runs/cp1` | `cshrc_cad` | `innovus` | [power_grid.tcl](../../rtlKGD/pnr/scripts/power_grid.tcl) | 1.0 µm M4/M5 rings, 38 M1 rails, 0 DRC |
| 10 | Placement | `pnr/runs/p1` | `cshrc_cad` | `innovus` | [placement.tcl](../../rtlKGD/pnr/scripts/placement.tcl) | 452 legal cells, +16.868 ns setup WNS, 0% overflow |
| 11–12 | CTS & post-CTS STA | `pnr/runs/c1` | `cshrc_cad` | `innovus` | [cts_11_12.tcl](../../rtlKGD/pnr/scripts/cts_11_12.tcl) | 454 cells (+2 `CLKBUFX12`), 4 ps skew, +16.873 / +0.057 ns |
| 13 | Routing | `pnr/runs/rt1` | `cshrc_cad` | `innovus` | [route_13.tcl](../../rtlKGD/pnr/scripts/route_13.tcl) | 468 nets routed, 0 DRC/connectivity errors |
| 14 | Extraction & STA | `extraction/runs/ex1` | `cshrc_cad` | `innovus` (TQuantus) | [extract_sta_14.tcl](../../rtlKGD/extraction/scripts/extract_sta_14.tcl) | 3 SPEFs; +15.426 / +0.056 ns; 7 max-cap violations |
| 15a | Driver-sizing ECO | `pnr/runs/eco1` | `cshrc_cad` | `innovus` | [resize_15.tcl](../../rtlKGD/pnr/scripts/resize_15.tcl) | 2 `BUFX2→BUFX3`, 5 `NOR2XL→NOR2X1`, 0 DRC |
| 15b | Fill & GDSII | `pv/runs/pv1` | `cshrc_cad` | `innovus` | [fill_stream_15.tcl](../../rtlKGD/pv/scripts/fill_stream_15.tcl) | 828 fillers, `fifo16x8_m2.gds` (824,658 B) |
| 15c | DRC / LVS / ERC | `pv/runs/pv1` | `cshrc_cad` | `tclsh` (Assura) | [assura_15.tcl](../../rtlKGD/pv/scripts/assura_15.tcl), [erc_checks.rul](../../rtlKGD/pv/scripts/erc_checks.rul) | 0 DRC, LVS match, 7/7 ERC pass |
| 15d | Post-fill STA & SDF | `pv/runs/pv1/work/timing` | `cshrc_cad` | `innovus` (TQuantus) | [postfill_sta_15.tcl](../../rtlKGD/pv/scripts/postfill_sta_15.tcl) | Setup +15.613 slow / +16.951 typ; hold +0.087 fast / +0.056 typ |
| 16 | Final ATPG & GLS | `dft/runs/a2` | `mentor` then `cad` | `tessent`, `tclsh` (`xrun`) | [atpg_16.do](../../rtlKGD/dft/scripts/atpg_16.do), [xcelium_16.tcl](../../rtlKGD/sim/scripts/xcelium_16.tcl) | 100.00% cov (4268 faults, 85 pats); GLS + serial/parallel PASS |
| 17 | Release packaging | `release/rel1` | `bash` | `tclsh`, `sha256sum` | [release_17.tcl](../../rtlKGD/release/scripts/release_17.tcl) | 21 packaged files verified by `SHA256SUMS` |

*Shared files sourced across Genus steps:* [design.tcl](../../rtlKGD/config/design.tcl), [fifo16x8.sdc](../../rtlKGD/constraints/fifo16x8.sdc), [fifo16x8_sweep.sdc](../../rtlKGD/constraints/fifo16x8_sweep.sdc).

---

## Step 0: RTL simulation

Verify the original FIFO RTL against the self-checking reference-model testbench and dump the VCD used later for pre-layout power (Step 5).

- **Tool & env:** Cadence Xcelium (`~/cshrc_cad`)
- **Reference run:** `sim/rtl/rtl_selfcheck_20261201/`
- **Inputs:**
  - `rtl/fifo16x8_m2.v` (65-line RTL)
  - `tb/fifo16x8_m2_a_tb.v` (self-checking testbench; pass `+dump` to write VCD)
- **Bash setup (paste one by one):**
  ```bash
  cd /home/student/rtlKGD/sim/rtl
  mkdir -p r1
  cd r1
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  xrun -64bit -access +rwc -timescale 1ns/1ps ../../../rtl/fifo16x8_m2.v ../../../tb/fifo16x8_m2_a_tb.v +dump
  ```
- **Outputs & check:**
  - `fifo16x8_m2_a.vcd` — activity waveform (used in Step 5)
  - `xrun.log` — look for `PASS fifo16x8_m2_a_tb: FIFO matched the reference model` at `1880 ns` (0 errors; ignore 1 benign `DLCPTH` warning from shared `cds.lib`).
  - Type `exit` when leaving `csh`.

---

## Step 1: Generic synthesis

Elaborate the RTL and run `syn_generic` only (no 90 nm library cells mapped yet).

- **Tool & env:** Cadence Genus (`~/cshrc_cad`)
- **Reference run:** `synth/runs/syn_generic_20261205_01/`
- **Script:** [synth_unmapped.tcl](../../rtlKGD/synth/scripts/synth_unmapped.tcl)
- **Inputs:** Reads directly from `/home/student/rtlKGD/synth/runs/syn_genus_20261202_02/inputs/` (`config/design.tcl`, `lib/typical.lib`, `rtl/fifo16x8_m2.v`, `constraints/fifo16x8.sdc`).
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/synth/runs
  mkdir -p g1/work
  cp -a syn_generic_20261205_01/inputs g1/
  cd g1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  genus -abort_on_error -batch -no_gui -disable_user_startup -log genus -files ../inputs/synth/scripts/synth_unmapped.tcl
  ```
- **Optional GUI:** Drop `-batch -no_gui`, then at the `genus:` prompt run `gui_show` and `gui_sv_load [get_db designs fifo16x8_m2]`.
- **Outputs & check:**
  - `fifo16x8_m2_unmapped.v` (written directly inside `work/`) — 544 generic primitives including 146 `CDN_flop` instances, zero `gsclib090` cells.
  - `genus.log` — exit 0, zero unresolved references, 523 internal generic instances.

---

## Step 2: Technology mapping

Run `syn_generic` + `syn_map` (stops before `syn_opt`) to map the FIFO to 90 nm `gsclib090` standard cells.

- **Tool & env:** Cadence Genus (`~/cshrc_cad`)
- **Reference run:** `synth/runs/syn_map_20261205_01/`
- **Script:** [synth_map_only.tcl](../../rtlKGD/synth/scripts/synth_map_only.tcl)
- **Inputs:** Same archived inputs in `/home/student/rtlKGD/synth/runs/syn_genus_20261202_02/inputs/` (`design.tcl`, `typical.lib`, `fifo16x8_m2.v`, `fifo16x8.sdc`).
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/synth/runs
  mkdir -p m1/work
  cp -a syn_map_20261205_01/inputs m1/
  cd m1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  genus -abort_on_error -batch -no_gui -disable_user_startup -log genus -files ../inputs/synth/scripts/synth_map_only.tcl
  ```
- **Outputs & check:**
  - `fifo16x8_m2_mapped.v` (written directly inside `work/`) — **322 cells** across 26 `gsclib090` cell types, **4426.351 µm²**, setup slack **+17.1596 ns** at 20 ns.
  - In the reference run, an interactive collector also ran `report_gates`, `report_area`, `report_qor`, and `report_timing`; if you run without `-batch -no_gui`, type those commands at the `genus:` prompt.

---

## Bonus: Combined optimized synthesis baseline

This is the 2 December all-in-one script (`syn_generic` + `syn_map` + `syn_opt`) you ran earlier in `t1`.

- **Tool & env:** Cadence Genus (`~/cshrc_cad`)
- **Reference run:** `synth/runs/syn_genus_20261202_02/`
- **Script:** [synth.tcl](../../rtlKGD/synth/scripts/synth.tcl)
- **Inputs:** Staged `../inputs/` (`config/design.tcl`, `constraints/fifo16x8.sdc`, `lib/typical.lib`, `rtl/fifo16x8_m2.v`).
- **Bash setup (batch):**
  ```bash
  cd /home/student/rtlKGD/synth/runs
  mkdir -p t1/work
  cp -a syn_genus_20261202_02/inputs t1/
  cd t1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  setenv FIFO_PREFLIGHT 0
  genus -abort_on_error -batch -no_gui -files ../inputs/synth/scripts/synth.tcl
  ```
- **GUI schematic version:** Clear old outputs (`rm -rf ../reports ../outputs`), run `genus -files ../inputs/synth/scripts/synth.tcl`, wait for `FIFO_SYNTHESIS_COMPLETE`, then type:
  ```tcl
  gui_show
  gui_sv_load [get_db designs fifo16x8_m2]
  ```
  Optional highlight on the `full` driver gate:
  ```tcl
  set full_drv [get_db [get_db [get_db ports full] .net] .driver_pins .inst]
  gui_sv_highlight -color yellow -zoomto $full_drv
  ```
- **Outputs & check:** `../outputs/fifo16x8_m2_mapped.v`, `../outputs/fifo16x8_m2_mapped.sdc`, `../reports/{qor,area,timing}.rpt` — **313 cells**, 0 setup violations (`cat ../reports/qor.rpt`).

---

## Step 3: Pre-layout STA and area sweep

Check timing at `20.0`, `3.0`, and `2.5` ns on both the fixed Step 2 netlist and freshly remapped netlists.

- **Tool & env:** Cadence Tempus and Genus (`~/cshrc_cad`)
- **Reference run:** `sta/runs/sta_sweep_20261205_01/`
- **Scripts:** [synth_timing_sweep.tcl](../../rtlKGD/synth/scripts/synth_timing_sweep.tcl), [sta_pre_layout.tcl](../../rtlKGD/sta/scripts/sta_pre_layout.tcl), [sta_hold_details.tcl](../../rtlKGD/sta/scripts/sta_hold_details.tcl), [fifo16x8_sweep.sdc](../../rtlKGD/constraints/fifo16x8_sweep.sdc)
- **Inputs:**
  - Step 2 mapped netlist (`synth/runs/syn_map_20261205_01/outputs/fifo16x8_m2_mapped.v`)
  - Archived `typical.lib`, `design.tcl`, `fifo16x8_m2.v`
  - Environment variables: `FIFO_CLOCK_NS` (`20.0`, `3.0`, or `2.5`) and `FIFO_STA_NETLIST` (path to the Verilog to time)
- **Bash setup for the 2.5 ns case.** Repeat for 20 ns and 3 ns.
  ```bash
  cd /home/student/rtlKGD/sta/runs
  mkdir -p sw1/cases/2p5ns/{fixed_sta/hold_details,remap,remapped_sta/hold_details}
  cp -a sta_sweep_20261205_01/inputs sw1/
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  setenv FIFO_CLOCK_NS 2.5
  ```

  **3a.** Check timing on the fixed Step 2 netlist. Keep the input redirection from `/dev/null` so Tempus exits when the script finishes.
  ```csh
  cd /home/student/rtlKGD/sta/runs/sw1/cases/2p5ns/fixed_sta
  setenv FIFO_STA_NETLIST /home/student/rtlKGD/synth/runs/syn_map_20261205_01/outputs/fifo16x8_m2_mapped.v
  tempus -no_gui -files ../../../inputs/sta_pre_layout.tcl < /dev/null
  ```

  **3b.** Inspect hold and reset removal separately.
  ```csh
  cd hold_details
  tempus -no_gui -files ../../../../inputs/sta_hold_details.tcl < /dev/null
  ```

  **3c.** Remap the design in Genus at 2.5 ns.
  ```csh
  cd ../../remap
  genus -abort_on_error -batch -no_gui -disable_user_startup -log genus -files ../../../inputs/synth_timing_sweep.tcl < /dev/null
  ```

  **3d.** Check timing on the new netlist.
  ```csh
  cd ../remapped_sta
  setenv FIFO_STA_NETLIST /home/student/rtlKGD/sta/runs/sw1/cases/2p5ns/remap/fifo16x8_m2_mapped.v
  tempus -no_gui -files ../../../inputs/sta_pre_layout.tcl < /dev/null
  ```
- **Outputs & check:** Inside each `fixed_sta/` or `remapped_sta/`: `clocks.rpt`, `timing_checks.rpt`, `setup.rpt`, `hold.rpt`, `timing_summary.rpt` (read slack from `setup.rpt` and `hold.rpt`, not `timing_summary.rpt`). Inside `remap/`: `fifo16x8_m2_mapped.v`.
  - Reference setup slack (20 / 3 / 2.5 ns): **+17.161 / +0.161 / −0.339 ns** (fixed) → **+17.161 / +0.205 / +0.004 ns** (remapped).
  - Reference remap cells/area: **322 / 321 / 327 cells** (`4426.351 / 4442.246 / 4523.991 µm²`).
  - Always keep `< /dev/null` on batch `tempus` so it exits cleanly instead of waiting on stdin.

---

## Step 4: Formal equivalence (LEC)

Mathematically prove the remapped gate-level netlist equals the golden RTL across all 156 compare points (10 primary outputs + 146 flip-flops).

- **Tool & env:** Cadence Conformal LEC (`~/cshrc_cad`)
- **Reference run:** `lec/runs/lec_remap_20261205_01/` (has `cases/3ns/` and `cases/2p5ns/`)
- **Script:** [rtl2remap.do](../../rtlKGD/lec/scripts/rtl2remap.do) *(a `.do` file, not `.tcl`)*
- **Inputs (in `../inputs/`):** `typical.lib`, golden `fifo16x8_m2.v`, revised `fifo16x8_m2_mapped.v`.
- **Bash setup for `2p5ns`.** Use `3ns` for the other case.
  ```bash
  cd /home/student/rtlKGD/lec/runs
  mkdir -p l1/cases/2p5ns/work
  cp -a lec_remap_20261205_01/cases/2p5ns/inputs l1/cases/2p5ns/
  cp -a lec_remap_20261205_01/cases/2p5ns/work/rtl2remap.do l1/cases/2p5ns/work/
  cd l1/cases/2p5ns/work
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  lec -nogui -nolicwait -dofile rtl2remap.do -logfile conformal.log < /dev/null
  ```
- **Outputs & check:** `conformal.log` — **156 Equivalent**, 0 Non-equivalent, 0 Unmapped, 0 Aborted, no black boxes.

---

## Step 5: Pre-layout power estimation

Estimate vectorless (default activity) vs VCD-driven power on the 322-cell Step 2 mapped netlist at 1.0 V, 25 °C, 20 ns.

- **Tool & env:** Cadence Genus with Joules engine (`~/cshrc_cad`)
- **Reference run:** `synth/runs/power_prelayout_20261205_01/`
- **Script:** [power_pre_layout.tcl](../../rtlKGD/synth/scripts/power_pre_layout.tcl)
- **Inputs (in `../inputs/`):** `typical.lib`, `fifo16x8_m2_mapped.v` (Step 2), `fifo16x8.sdc`, `fifo16x8_m2_a.vcd` (Step 0).
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/synth/runs
  mkdir -p pw1/work
  cp -a power_prelayout_20261205_01/inputs pw1/
  cd pw1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  genus -abort_on_error -batch -no_gui -disable_user_startup -log genus -files ../inputs/power_pre_layout.tcl < /dev/null
  ```
- **Outputs & check:** Look for `FIFO_POWER_COMPLETE`. Reports in `../reports/`: `design_checks.rpt`, `power_default.rpt` (**204.926 µW**), `power_vcd.rpt` (**178.412 µW**; 12/12 inputs, 10/10 outputs, 146/146 flops annotated).

---

## Step 6a: DFT preflight

Check that every flip-flop in the RTL obeys scan DFT rules (clean clock `clk`, clean async reset `rst_n` active-low, shift enable `scan_en` active-high).

- **Tool & env:** Cadence Genus (`~/cshrc_cad`)
- **Reference run:** `synth/runs/dft_preflight_20261205_01/`
- **Script:** [dft_preflight.tcl](../../rtlKGD/synth/scripts/dft_preflight.tcl)
- **Inputs (`../inputs/`):** `config/design.tcl`, `constraints/fifo16x8.sdc`, `lib/typical.lib`, `rtl/fifo16x8_m2.v`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/synth/runs
  mkdir -p df1/work
  cp -a dft_preflight_20261205_01/inputs df1/
  cd df1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  genus -abort_on_error -batch -no_gui -disable_user_startup -log genus -files ../inputs/synth/scripts/dft_preflight.tcl < /dev/null
  ```
- **Outputs & check:** Prints `FIFO_DFT_PREFLIGHT_COMPLETE`. Check `../reports/{dft_rules,scan_setup,scan_pass,scan_fail}.rpt` — **146 passing registers**, **0 failing**, **0 rule violations**.

---

## Step 6b: Scan chain insertion

Synthesize from RTL with scan flip-flops (`SDFFRHQX1`) and stitch one 146-flop scan chain (`scan_in` → `scan_out`).

- **Tool & env:** Cadence Genus (`~/cshrc_cad`)
- **Reference run:** `synth/runs/scan_insert_20261205_01/` *(note: `scan_insert_20261202_02` uses the exact same `scan_insert.tcl`)*
- **Script:** [scan_insert.tcl](../../rtlKGD/synth/scripts/scan_insert.tcl)
- **Inputs (`../inputs/`):** `config/design.tcl`, `constraints/fifo16x8.sdc`, `lib/typical.lib`, `rtl/fifo16x8_m2.v`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/synth/runs
  mkdir -p s1/work
  cp -a scan_insert_20261205_01/inputs s1/
  cd s1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  genus -abort_on_error -batch -no_gui -files ../inputs/synth/scripts/scan_insert.tcl
  ```
- **Outputs & check:** Prints `FIFO_SCAN_INSERT_COMPLETE`.
  - `../outputs/fifo16x8_m2_scan.v` — **448 cells**, **5383.073 µm²**, 1 chain of **146 flops** (128 memory + 8 `dout` + two 5-bit pointers).
  - `cat ../reports/scan_summary.rpt` and `cat ../reports/qor.rpt`.

---

## Step 6c: Pre-layout stuck-at ATPG

Compile the 90 nm Verilog cell library into a Tessent `.mdt` model, then generate stuck-at fault test patterns.

> [!IMPORTANT]
> This step switches to **Siemens/Mentor** (`~/cshrc_mentor`). If you are in a Cadence `csh`, type `exit` first!

- **Tool & env:** Siemens LibComp & Tessent Shell (`~/cshrc_mentor`)
- **Reference run:** `dft/runs/atpg_tessent_20261205_01/`
- **Scripts:** [build_mdt.do](../../rtlKGD/dft/scripts/build_mdt.do), [atpg_stuck_at.do](../../rtlKGD/dft/scripts/atpg_stuck_at.do), [fifo_scan.testproc](../../rtlKGD/dft/scripts/fifo_scan.testproc) *(no `.tcl` files here — Tessent uses `.do` and `.testproc`)*
- **Inputs (`../inputs/`):** `lib/typical.v`, `netlist/fifo16x8_m2_scan.v` (from Step 6b), `dft/scripts/{build_mdt.do,atpg_stuck_at.do,fifo_scan.testproc}`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/dft/runs
  mkdir -p a1/{work,reports,outputs}
  cp -a atpg_tessent_20261205_01/inputs a1/
  cd a1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Mentor C-shell**
  ```csh
  source ~/cshrc_mentor
  ```

  Compile the 90 nm Verilog cell models into `gsclib090_typical.mdt`.
  ```csh
  libcomp ../inputs/lib/typical.v -dofile ../inputs/dft/scripts/build_mdt.do
  ```

  Generate stuck-at ATPG patterns.
  ```csh
  tessent -shell -logfile tessent_atpg.log -replace -dofile ../inputs/dft/scripts/atpg_stuck_at.do
  ```
- **Outputs & check:**
  - `work/gsclib090_typical.mdt` — **483 models** compiled.
  - Prints `FIFO_ATPG_STUCK_COMPLETE`.
  - `../reports/atpg_statistics.rpt` — **100.00%** test/fault coverage across **4244 faults** in **82 patterns** (3215 DS, 1029 DI, 0 AU/UT).
  - `../outputs/`: `fifo16x8_m2_stuck_parallel_tb.v`, `fifo16x8_m2_stuck_serial_tb.v`, `fifo16x8_m2_stuck.stil` (plus pattern sidecar files).
  - *(To simulate the generated testbenches in Xcelium, `exit` Mentor `csh`, open Cadence `csh` with `source ~/cshrc_cad`, and run `xrun -64bit` on the parallel/serial TB + `typical.v` + `fifo16x8_m2_scan.v`.)*
  - **Remember to type `exit`** before moving to Step 6d (Cadence)!

---

## Step 6d: Genus-to-Innovus handoff

Export the functional SDC (with `set_case_analysis 0 [get_ports scan_en]`) and the native `SCANDEF` so Innovus knows the 146 scan flops can be reordered during placement.

- **Tool & env:** Cadence Genus (`~/cshrc_cad`)
- **Reference run:** `synth/runs/scan_pnr_handoff_20261205_01/`
- **Scripts:** Staged `scan_insert.tcl` inside `scan_pnr_handoff_20261205_01/inputs/synth/scripts/` (which sources [scan_pnr_handoff.tcl](../../rtlKGD/synth/scripts/scan_pnr_handoff.tcl) at the end — do **not** run `scan_pnr_handoff.tcl` by itself).
- **Inputs (`../inputs/`):** Same scan-build inputs plus staged `scan_pnr_handoff.tcl`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/synth/runs
  mkdir -p h1/work
  cp -a scan_pnr_handoff_20261205_01/inputs h1/
  cd h1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  genus -abort_on_error -batch -no_gui -files ../inputs/synth/scripts/scan_insert.tcl
  ```
- **Outputs & check:**
  - `../outputs/fifo16x8_m2_scan.v` (matches Step 6b apart from timestamp comment)
  - `../outputs/fifo16x8_m2_scan.sdc` (20 ns functional SDC with `set_case_analysis 0 [get_ports scan_en]`)
  - `../outputs/fifo16x8_m2_scan.scandef` (1 chain, 146 `FLOATING` flops from `scan_in` to `scan_out`)

---

## Step 7: Innovus design import

Load the ATPG-tested scan netlist, combined 90 nm LEF, MMMC timing/RC view, and `SCANDEF` into Innovus, and save the unplaced checkpoint.

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pnr/runs/innovus_import_20261205_01/`
- **Scripts:** [innovus_import.tcl](../../rtlKGD/pnr/scripts/innovus_import.tcl) (reads [import_mmmc.tcl](../../rtlKGD/pnr/scripts/import_mmmc.tcl))
- **Inputs (`../inputs/`):**
  - `netlist/fifo16x8_m2_scan.v` (exact ATPG-tested Verilog)
  - `constraints/fifo16x8_m2_scan.sdc` (unit lines omitted because `innovus_import.tcl` sets `1ns` / `1pf`)
  - `fifo16x8_m2_scan.scandef` (or staged scan DEF path in `inputs/`)
  - `lib/gsclib090_translated.lef`, `lib/typical.lib`, `lib/gpdk090.lef.extended.CapTbl`, `lib/gpdk090_9l.tch`
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/pnr/runs
  mkdir -p i1/{work,reports,outputs,db}
  cp -a innovus_import_20261205_01/inputs i1/
  cd i1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  innovus -no_gui -files ../inputs/pnr/scripts/innovus_import.tcl -log innovus_import
  ```
- **Outputs & check:**
  - Prints `FIFO_IMPORT_COMPLETE top=fifo16x8_m2 cells=448 masters=27 signal_ports=25`.
  - `../db/fifo_import.enc.dat/` — saved unplaced Innovus checkpoint (23 files).
  - `../reports/imported_scan.def` and import check reports.

---

## Step 8: Floorplanning

Create the core box, die box, 6.0 µm ring margins (snapped to 6.09 µm on the 0.005 µm grid), and 37 standard-cell rows at ~55% utilization.

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pnr/runs/floorplan_20261206_01/`
- **Script:** [floorplan.tcl](../../rtlKGD/pnr/scripts/floorplan.tcl)
- **Inputs (`../inputs/`):** `fifo_import.enc.dat/` (Step 7 checkpoint), `pnr/scripts/floorplan.tcl`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/pnr/runs
  mkdir -p f1/{work,reports,outputs,db}
  cp -a floorplan_20261206_01/inputs f1/
  cd f1/work
  (cd ../inputs && sha256sum -c SHA256SUMS && sha256sum -c UPSTREAM_DB_SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  innovus -no_gui -files ../inputs/pnr/scripts/floorplan.tcl -log floorplan
  ```
  *(Creating `reports`, `outputs`, `db` upfront is required — `floorplan.tcl` does not call `file mkdir`.)*
- **Optional GUI view:** Run `innovus`, then at `innovus>` run:
  ```tcl
  restoreDesign ../db/fifo_floorplan.enc.dat fifo16x8_m2
  ```
- **Outputs & check:**
  - Prints `FIFO_FLOORPLAN_COMPLETE top=fifo16x8_m2 cells=448 placement=unplaced`.
  - `../db/fifo_floorplan.enc.dat/` (23 files), `../outputs/fifo_floorplan.def`, `../reports/floorplan_checks.rpt`.
  - Verified geometry: core **101.50 × 96.57 µm**, die **113.68 × 108.75 µm**, margins **6.09 µm**, **37 rows**, **54.9189%** utilization.

---

## Step 9a: Signal pin assignment

Place and fix all 25 signal pins on track (`Metal3` for left/right, `Metal2` for top/bottom). Note that Steps 9a and 9b share one run directory (`cp1`).

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pnr/runs/chip_plan_20261206_01/`
- **Script:** [pin_assignment.tcl](../../rtlKGD/pnr/scripts/pin_assignment.tcl)
- **Inputs (`../inputs/`):** `fifo_floorplan.enc.dat/` (Step 8 checkpoint), `pnr/scripts/pin_assignment.tcl`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/pnr/runs
  mkdir -p cp1/{work,reports,outputs,db}
  cp -a chip_plan_20261206_01/inputs cp1/
  cd cp1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  innovus -no_gui -files ../inputs/pnr/scripts/pin_assignment.tcl -log pins
  ```
- **Outputs & check:**
  - Prints `FIFO_PINS_COMPLETE top=fifo16x8_m2`.
  - `../db/fifo_pins.enc.dat/` (input for Step 9b), `../outputs/fifo_pins.def`, `../reports/pin_checks.rpt`.
  - **25 fixed pins**: 9 left + 11 right on `Metal3`, 2 top + 3 bottom on `Metal2` (`0.14 × 0.60 µm`, `2.90 µm` pitch).

---

## Step 9b: Power ring and rail grid

Build the `VDD`/`VSS` rings on `Metal4`/`Metal5`, top supply pins on `Metal5`, and 38 `Metal1` followpin row rails. Run immediately after Step 9a in the **same** `cp1/work` folder.

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pnr/runs/chip_plan_20261206_01/`
- **Script:** [power_grid.tcl](../../rtlKGD/pnr/scripts/power_grid.tcl)
- **Inputs:** `../db/fifo_pins.enc.dat/` (just produced by Step 9a in the same `cp1` folder).
- **Commands (already inside `cp1/work` in Cadence `csh`):**
  ```csh
  innovus -no_gui -files ../inputs/pnr/scripts/power_grid.tcl -log power_grid
  ```
- **Optional GUI view:** `innovus` → `restoreDesign ../db/fifo_chip_plan.enc.dat fifo16x8_m2`.
- **Outputs & check:**
  - Prints `FIFO_POWER_GRID_COMPLETE top=fifo16x8_m2`.
  - `../db/fifo_chip_plan.enc.dat/` (25 files), `../outputs/fifo_chip_plan.def`, `../reports/pg_connectivity.rpt`, `../reports/pg_drc.rpt`.
  - `1.0 µm` `VDD`/`VSS` rings on `Metal4`/`Metal5`, **38** `Metal1` rails (`0.36 µm` wide, 19 per net), 0 special-net DRC/connectivity errors.

---

## Step 10: Standard-cell placement

Place all standard cells legally into the 37 rows, reorder the 146-flop scan chain to cut wirelength, buffer high-fanout nets, and check pre-CTS timing and congestion.

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pnr/runs/place_20261206_01/`
- **Script:** [placement.tcl](../../rtlKGD/pnr/scripts/placement.tcl)
- **Inputs (`../inputs/`):** `fifo_chip_plan.enc.dat/` (Step 9b checkpoint), `pnr/scripts/placement.tcl`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/pnr/runs
  mkdir -p p1/{work,reports,outputs,db}
  cp -a place_20261206_01/inputs p1/
  cd p1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  innovus -no_gui -files ../inputs/pnr/scripts/placement.tcl -log placement
  ```
- **Optional GUI view:** `innovus` → `restoreDesign ../db/fifo_placed.enc.dat fifo16x8_m2` (run bare `displayScanChain` to visualize the reordered chain — Innovus 20.14 does not take `-color`).
- **Outputs & check:**
  - Prints `FIFO_PLACEMENT_COMPLETE top=fifo16x8_m2 cells=452 placement=placed`.
  - `../db/fifo_placed.enc.dat/` (26 files), `../outputs/fifo_placed.def`, `../outputs/fifo16x8_m2_placed.v`, `../reports/timing/fifo_placed.summary.gz`, `../reports/congestion_overflow.rpt`.
  - **452 legal cells** (+2 `BUFX2` each on `rst_n` and `scan_en`), **55.104%** density, **0.00%** overflow, pre-CTS setup WNS **+16.868 ns**, 0 violations.

---

## Steps 11 and 12: Clock tree synthesis and post-CTS timing

Build the balanced `clk` tree across all 146 sinks using explicit 90 nm clock buffers, then run post-CTS setup and hold timing.

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pnr/runs/cts_20261206_01/`
- **Script:** [cts_11_12.tcl](../../rtlKGD/pnr/scripts/cts_11_12.tcl) *(automatically creates `../db`, `../outputs`, `../reports/{setup,hold}`)*
- **Inputs (`../inputs/`):** `fifo_placed.enc.dat/` (Step 10 checkpoint), `pnr/scripts/cts_11_12.tcl`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/pnr/runs
  mkdir -p c1/work
  cp -a cts_20261206_01/inputs c1/
  cd c1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  innovus -no_gui -files ../inputs/pnr/scripts/cts_11_12.tcl -log cts
  ```
- **Optional GUI view:** `innovus` → `restoreDesign ../db/fifo_cts.enc.dat fifo16x8_m2`.
- **Outputs & check:**
  - `../db/fifo_cts.enc.dat/` (34 files), `../outputs/fifo_cts.def`, `../outputs/fifo16x8_m2_cts.v`, `../reports/ccopt_spec.tcl` (generated during run), `../reports/skew_groups.rpt`, `../reports/{setup,hold}/`.
  - **454 cells** (+2 `CLKBUFX12`), **4 ps** skew, 85–90 ps late insertion delay, setup WNS **+16.873 ns**, hold WNS **+0.057 ns**, 0 timing violations. (Pre-route geometry markers clear in Step 13.)

---

## Step 13: Global and detailed routing

Route all 468 regular signal nets using NanoRoute and run native DRC and connectivity checks.

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pnr/runs/route_20261206_01/`
- **Script:** [route_13.tcl](../../rtlKGD/pnr/scripts/route_13.tcl)
- **Inputs (`../inputs/`):** `fifo_cts.enc.dat/` (Steps 11–12 checkpoint), `pnr/scripts/route_13.tcl`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/pnr/runs
  mkdir -p rt1/work
  cp -a route_20261206_01/inputs rt1/
  cd rt1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  innovus -no_gui -files ../inputs/pnr/scripts/route_13.tcl -log route
  ```
- **Optional GUI view:** `innovus` → `restoreDesign ../db/fifo_routed.enc.dat fifo16x8_m2`.
- **Outputs & check:**
  - `../db/fifo_routed.enc.dat/` (34 files), `../outputs/fifo_routed.def`, `../outputs/fifo16x8_m2_routed.v`, `../reports/` DRC & connectivity reports.
  - All **468 regular nets** detailed-routed; all 148 CTS clock geometry markers cleared; **0 DRC**, **0 connectivity errors**.

---

## Step 14: Parasitic extraction and post-route STA

Extract RC parasitics across `typical` (25 °C), `slow` (125 °C), and `fast` (0 °C) corners using TQuantus and run post-route multi-corner STA.

- **Tool & env:** Cadence Innovus with TQuantus (`~/cshrc_cad`)
- **Reference run:** `extraction/runs/extract_20261206_01/`
- **Script:** [extract_sta_14.tcl](../../rtlKGD/extraction/scripts/extract_sta_14.tcl)
- **Inputs (`../inputs/`):** `fifo_routed.enc.dat/` (Step 13 checkpoint, including its internal `mmmc/views/func_typ/latency.sdc`), `lib/{typical,slow,fast}.lib`, `lib/gpdk090_9l.tch`.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/extraction/runs
  mkdir -p ex1/work
  cp -a extract_20261206_01/inputs ex1/
  cd ex1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  innovus -no_gui -files ../inputs/extraction/scripts/extract_sta_14.tcl -log extract
  ```
- **Outputs & check:**
  - `../outputs/fifo16x8_m2_{typical,slow,fast}.spef` (468 nets each).
  - `../db/fifo_extracted.enc.dat/` (42 files), `../reports/{setup,hold}/`.
  - Setup WNS **+15.426 ns**, hold WNS **+0.056 ns**, 0 setup/hold violations, **7 max-capacitance violations** (which drive Step 15a).

---

## Step 15a: Driver-sizing ECO

Upsize the 7 drivers flagged with max-capacitance violations in Step 14 and run incremental routing (`ecoRoute`).

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pnr/runs/route_20261206_02/`
- **Script:** [resize_15.tcl](../../rtlKGD/pnr/scripts/resize_15.tcl)
- **Inputs (`../inputs/`):** `fifo_extracted.enc.dat/` (Step 14 checkpoint), `resize_plan.txt`, env var `FIFO_RESIZE_PLAN` (Tcl list of `instance old_master new_master` triples).
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/pnr/runs
  mkdir -p eco1/work
  cp -a route_20261206_02/inputs eco1/
  cd eco1/work
  cat ../inputs/resize_plan.txt
  ```
  Verify that `resize_plan.txt` has seven `instance old_master new_master` rows and no header or comment lines.

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  setenv FIFO_RESIZE_PLAN "`tr '\n' ' ' < ../inputs/resize_plan.txt`"
  innovus -no_gui -files ../inputs/pnr/scripts/resize_15.tcl -log resize
  ```
  *(If `resize_plan.txt` contains comment or header lines, paste just the 7 `instance old_master new_master` triples inside `setenv FIFO_RESIZE_PLAN "..."` instead of `tr`.)*
- **Outputs & check:**
  - `../db/fifo_eco.enc.dat/` (34 files), `../outputs/fifo_eco.def`, `../outputs/fifo16x8_m2_eco.v`, `../reports/eco_{drc,connectivity,pg_connectivity}.rpt`.
  - 2 `BUFX2 → BUFX3` + 5 `NOR2XL → NOR2X1`; all 454 cells & 146 scan positions preserved; 0 DRC/connectivity errors.

---

## Step 15b: Filler insertion and GDSII stream-out

Add standard-cell fillers across empty row sites to ensure well/implant continuity, export the final GDSII (`fifo16x8_m2.gds`), and save both signal-only and power/ground Verilog netlists. Steps 15b, 15c, and 15d all run inside the **same** `pv1` folder.

- **Tool & env:** Cadence Innovus (`~/cshrc_cad`)
- **Reference run:** `pv/runs/pv_routed_20261206_01/`
- **Script:** [fill_stream_15.tcl](../../rtlKGD/pv/scripts/fill_stream_15.tcl)
- **Inputs (`../inputs/`):** `signoff_source.enc.dat/` (copy of Step 15a `fifo_eco.enc.dat`), `soce_gds.map`, `gds/*.gds` (standard-cell layout links).
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/pv/runs
  mkdir -p pv1/work
  cp -a pv_routed_20261206_01/inputs pv1/
  cd pv1/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Start C-shell from Bash**
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  innovus -no_gui -files ../inputs/pv/scripts/fill_stream_15.tcl -log fill_stream
  ```
- **Optional GUI view:** `innovus` → `restoreDesign ../db/fifo_filled.enc.dat fifo16x8_m2` (to highlight fillers: `selectInstByCellName FILL*; highlight -index 5; deselectAll`).
- **Outputs & check:**
  - `../outputs/fifo16x8_m2.gds` (**824,658 bytes**, 454 logic cells + **828 row fillers** + 27 pin labels).
  - `../outputs/fifo16x8_m2_routed.v` (signal-only final netlist) and `../outputs/fifo16x8_m2_pg.v` (includes `VDD`/`VSS` for LVS).
  - `../db/fifo_filled.enc.dat/` (41 files).
  - `../reports/filled_{native_drc,signal_connectivity,pg_connectivity}.rpt`.

---

## Step 15c: Assura DRC, LVS, and ERC

Run full-chip foundry Assura DRC, convert `fifo16x8_m2_pg.v` to CDL via `v2cdl`, and run Assura LVS + 7 ERC checks on nets and devices.

- **Tool & env:** `tclsh` calling Assura & `v2cdl` (`~/cshrc_cad`) — **not** `innovus`!
- **Reference run:** `pv/runs/pv_routed_20261206_01/`
- **Scripts:** [assura_15.tcl](../../rtlKGD/pv/scripts/assura_15.tcl), companion [erc_checks.rul](../../rtlKGD/pv/scripts/erc_checks.rul) (merged into staged `../inputs/extract_erc.rul`)
- **Inputs:** `../outputs/fifo16x8_m2.gds` and `../outputs/fifo16x8_m2_pg.v` (from Step 15b), `../inputs/assura/` decks, `../inputs/extract_erc.rul`.
- **Commands (stay in `pv1/work` in Cadence `csh`; `drc/`, `cdl/`, `lvs_erc/` must not already exist):**
  ```csh
  tclsh ../inputs/pv/scripts/assura_15.tcl
  ```
- **Outputs & check:**
  - `../reports/assura_pass.rpt` — `Assura DRC zero errors, LVS matched, ERC zero errors in seven rules per report.` + GDS SHA-256 (`cat ../reports/assura_pass.rpt`).
  - Detailed logs inside `work/drc/`, `work/cdl/`, and `work/lvs_erc/` (`fifo_lvs.cls` shows `Schematic and Layout Match`).

---

## Step 15d: Post-fill extraction, STA, and SDF export

Re-extract final parasitics on the filled, ECO-fixed layout and write the final SPEFs and SDFs.

> [!WARNING]
> Run this script from **`pv1/work/timing/`** (one level deeper than `work/`), because it restores `../../db/fifo_filled.enc.dat`.

- **Tool & env:** Cadence Innovus with TQuantus (`~/cshrc_cad`)
- **Reference run:** `pv/runs/pv_routed_20261206_01/work/timing/`
- **Script:** [postfill_sta_15.tcl](../../rtlKGD/pv/scripts/postfill_sta_15.tcl)
- **Inputs:** `../../db/fifo_filled.enc.dat/` (from Step 15b).
- **Commands (from `pv1/work` in Cadence `csh`):**
  ```csh
  mkdir -p timing
  cd timing
  innovus -no_gui -files ../../../inputs/pv/scripts/postfill_sta_15.tcl -log postfill_sta
  ```
- **Outputs & check (inside `pv1/work/timing/`):**
  - `outputs/fifo16x8_m2_{typical,slow,fast}.spef`
  - `outputs/fifo16x8_m2_postfill.sdf` and `outputs/fifo16x8_m2_postfill_typical.sdf`
  - `reports/{setup,hold}/` — Setup WNS **+15.613 ns** (slow) / **+16.951 ns** (typical); Hold WNS **+0.087 ns** (fast) / **+0.056 ns** (typical); **0 timing and 0 max-cap violations**.
  - Type `exit` to leave Cadence `csh` before Step 16's Tessent pass.

---

## Step 16: Final ATPG and gate-level simulation

Regenerate stuck-at ATPG patterns for the **final post-ECO/post-fill netlist** (which has 454 cells and the reordered scan chain), then run functional SDF-annotated GLS plus both serial and parallel ATPG pattern simulations in Xcelium.

> [!IMPORTANT]
> Step 16 uses **two** environments in sequence: **Mentor (`~/cshrc_mentor`)** for Tessent, then `exit` and switch to **Cadence (`~/cshrc_cad`)** for `xcelium_16.tcl`!

- **Tool & env:** Tessent Shell (`~/cshrc_mentor`), then `tclsh` calling `xrun` (`~/cshrc_cad`)
- **Reference run:** `dft/runs/atpg_routed_20261206_01/`
- **Scripts:** [atpg_16.do](../../rtlKGD/dft/scripts/atpg_16.do), [fifo_scan.testproc](../../rtlKGD/dft/scripts/fifo_scan.testproc), [xcelium_16.tcl](../../rtlKGD/sim/scripts/xcelium_16.tcl)
- **Inputs (`../inputs/`):** `netlist/fifo16x8_m2_scan.v` (byte-matched copy of final `fifo16x8_m2_routed.v`), `sdf/fifo16x8_m2_scan.sdf` (byte-matched copy of `fifo16x8_m2_postfill_typical.sdf`), `lib/gsclib090_typical.mdt`, `lib/typical.v`, functional GLS testbench.
- **Bash setup:**
  ```bash
  cd /home/student/rtlKGD/dft/runs
  mkdir -p a2/work
  cp -a atpg_routed_20261206_01/inputs a2/
  cd a2/work
  (cd ../inputs && sha256sum -c SHA256SUMS)
  ```

  **Bash** · Start a fresh shell for Tessent.
  ```bash
  csh
  ```

  **Mentor C-shell**
  ```csh
  source ~/cshrc_mentor
  tessent -shell -logfile tessent_atpg.log -replace -dofile ../inputs/dft/scripts/atpg_16.do
  exit
  ```

  **Back in Bash** · Start a fresh shell for the scan checks and Xcelium simulations.
  ```bash
  csh
  ```

  **Cadence C-shell**
  ```csh
  source ~/cshrc_cad
  tclsh ../inputs/sim/scripts/xcelium_16.tcl
  exit
  ```
- **Outputs & check:**
  - `../reports/atpg_statistics.rpt` — **100.00%** test/fault coverage over **4268 faults** in **85 patterns**.
  - `../outputs/fifo16x8_m2_stuck.stil`, `fifo16x8_m2_stuck_{serial,parallel}_tb.v`.
  - `../reports/xcelium_pass.rpt` — `146 scan positions match. Functional GLS and both ATPG simulations passed.` (Functional GLS passes at `1880 ns` with **1352 path delays** and **2482 timing checks** annotated, 0 SDF errors).
  - Logs inside `work/{scan,serial,parallel}/`.

---

## Step 17: GDSII release packaging

Cross-check that Step 16 simulated the **exact** final netlist and nominal SDF from Step 15, verify `assura_pass.rpt` and `xcelium_pass.rpt`, copy all deliverables into a clean release tree, and generate `SHA256SUMS`.

- **Tool & env:** `tclsh` and `sha256sum` (plain `bash` — no EDA license needed)
- **Reference run:** `release/fifo16x8_m2_20261206_01/`
- **Script:** [release_17.tcl](../../rtlKGD/release/scripts/release_17.tcl) (takes 3 arguments: `<pv-run> <final-atpg-run> <new-release-dir>`)
- **Inputs:** Completed Step 15 run directory + completed Step 16 run directory (byte-matched netlist and nominal SDF).
- **Package the release in Bash.** Use your `pv1` and `a2` runs. To test packaging alone, use the official `*_20261206_01` inputs.
  ```bash
  cd /home/student/rtlKGD
  tclsh dft/runs/atpg_routed_20261206_01/inputs/release/scripts/release_17.tcl \
      pv/runs/pv1 \
      dft/runs/a2 \
      release/rel1
  (cd release/rel1 && sha256sum -c SHA256SUMS)
  ```
  *(Note: `release/rel1` must **not** already exist before running `release_17.tcl`.)*
- **Outputs & check:**
  - Prints `Verified release at /home/student/rtlKGD/release/rel1`.
  - Contains `fifo16x8_m2.gds`, `netlists/`, `timing/`, `atpg/`, `reports/`, and `SHA256SUMS` (**21 files**, all `OK`).

---

## Troubleshooting quick reference

| Symptom / error | Cause | Fix |
| --- | --- | --- |
| `setenv: command not found` | The command reached Bash. | Enter `csh` on its own, wait for the new prompt and run the section's `source` line again. |
| A lone `>` after pasting in the shell | The shell is waiting for the rest of a command. | Press Ctrl+C once, check the prompt and enter the complete command again. |
| `genus: cannot open ...` or Tcl ignores script | Missing `-files` flag | Use `genus -files ../inputs/...` (not `genus ../inputs/...`). |
| `../inputs/...: No such file or directory` | Forgot `cp -a <ref>/inputs <practice>/`, or still in previous run's `work/` | Check `pwd` and `ls ../inputs`; copy `inputs` into your practice folder. |
| `libcomp: Command not found` or `tessent: Command not found` | Sourced `~/cshrc_cad` instead of `~/cshrc_mentor` | `exit` to bash, run `csh`, then `source ~/cshrc_mentor`. |
| `innovus` / `genus` / `xrun` fails after Tessent | Still inside Mentor `csh` | `exit` to bash, run `csh`, then `source ~/cshrc_cad`. |
| Commands fail at `@genus:root: >` or `innovus 1>` | Typing shell commands inside an EDA prompt | Type `exit` to get back to Linux shell. |
| `cannot open ../reports/...` or `../db/...` in Steps 6c, 7, 8, 9, 10 | Script expects sibling output folders to already exist | Run `mkdir -p <run>/{work,reports,outputs,db}` before launching the tool. |
| `Use a fresh ... work directory` in Steps 14–16 | The practice run already has results. | Choose a new practice folder at the same depth. Repeat the setup there so the previous results stay available for comparison. |
| `tempus` hangs after finishing script | Waiting on interactive stdin | Add `< /dev/null` at the end of the `tempus` command. |
| `displayScanChain -color red` errors in Innovus | `-color` unsupported in Innovus 20.14 | Run bare `displayScanChain`. |
| `gui_show` fails / no GUI window | `$DISPLAY` is empty | Enable X11 forwarding in MobaXterm session settings and reconnect. |

---

## Cleaning up practice folders

When you finish practicing (make sure you are in `bash`, never touch any `*_2026120*` folder):

```bash
rm -rf /home/student/rtlKGD/sim/rtl/r1 \
       /home/student/rtlKGD/synth/runs/{g1,m1,t1,pw1,df1,s1,h1} \
       /home/student/rtlKGD/sta/runs/sw1 \
       /home/student/rtlKGD/lec/runs/l1 \
       /home/student/rtlKGD/dft/runs/{a1,a2} \
       /home/student/rtlKGD/pnr/runs/{i1,f1,cp1,p1,c1,rt1,eco1} \
       /home/student/rtlKGD/extraction/runs/ex1 \
       /home/student/rtlKGD/pv/runs/pv1 \
       /home/student/rtlKGD/release/rel1
```
