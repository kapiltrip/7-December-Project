# Project directory structure

[Project index](README.md) · [Server log](logs.txt) · [Synthesis file locations](#synthesis-file-locations)

## College server

**Latest recorded state** · The synthesis paths and FIFO inputs were checked live on 2 December 2026 at 09:08 IST. The rest of the tree follows the 1 December snapshot. Paths are relative to `rtlKGD/`. [logs.txt](logs.txt)

```text
rtlKGD/
├── config/
├── constraints/
├── extraction/
├── genus.cmd
├── genus.log
├── lec/
│   ├── rtl2syn/
│   └── syn2pnr/
├── pnr/
│   ├── runs/
│   │   └── baseline/
│   │       ├── db/
│   │       ├── outputs/
│   │       └── reports/
│   └── scripts/
├── pv/
│   ├── drc/
│   └── lvs/
├── release/
├── reports/
├── rtl/
│   └── fifo16x8_m2.v
├── sim/
│   ├── gls/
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
├── synth/
│   ├── runs/
│   │   ├── baseline/
│   │   │   ├── outputs/
│   │   │   └── reports/
│   │   └── syn_genus_20261202_01/
│   │       └── work/
│   │           ├── fv/
│   │           ├── preflight.cmd
│   │           ├── preflight.console.log
│   │           ├── preflight.log
│   │           ├── preflight.sdc
│   │           └── preflight.tcl
│   └── scripts/
└── tb/
    ├── fifo16x8_m2_a_tb.v
    └── fifo16x8_m2_tb.v
```

| Stage | Recorded state |
| --- | --- |
| RTL and testbench | `rtl/fifo16x8_m2.v` unchanged and `tb/fifo16x8_m2_a_tb.v` added; all copies verified by SHA-256 (baseline `tb/fifo16x8_m2_tb.v` preserved) |
| RTL simulation | Self-checking Xcelium PASS (`rtl_selfcheck_20261201`, 1880 ns, VCD + log in `sim/rtl/rtl_selfcheck_20261201/`); 2026-11-30 baseline preserved in `sim/rtl/` |
| Synthesis | Genus license and RTL elaboration verified. Config, SDC, and Genus Tcl are local drafts. Mapping is pending |
| Equivalence, place and route, extraction, timing, physical verification, and release | Stage folders created. Results are pending in the saved record |

## Synthesis file locations

The Genus preflight files are in `synth/runs/syn_genus_20261202_01/work/`. The tool's help command also generated `genus.cmd` and `genus.log` at the project root.

| Planned server path | Contents |
| --- | --- |
| `config/design.tcl` | Top module, FIFO width and depth, and the 20 ns clock target |
| `constraints/fifo16x8.sdc` | Clock and provisional input and output timing, input slew, output load, and reset release assumptions |
| `synth/scripts/synth.tcl` | Genus elaboration, timing checks, synthesis, mapping, and exports |
| `synth/runs/syn_genus_20261202_01/inputs/` | Copies of the RTL, config, SDC, and run script used for the run, with checksums |
| `synth/runs/syn_genus_20261202_01/work/` | Genus logs and tool work files |
| `synth/runs/syn_genus_20261202_01/reports/` | Clock, timing intent, timing, area, and mapped design reports |
| `synth/runs/syn_genus_20261202_01/outputs/` | `fifo16x8_m2_mapped.v` and `fifo16x8_m2_mapped.sdc` |

The proposed first mapped run uses the campus 90 nm `typical.lib`. All 479 cell areas are populated and agree with the matching LEF footprints within 1%. The 45 nm Liberty view used in preflight has zero cell areas. [CleanContext.txt](CleanContext.txt)

## Local workspace and GitHub

The [README](README.md) lists the tracked notes. The initial local folder also contains `ReportsFormat/` for templates and `.local/` for the preserved private notes. The GitHub tree represents the versioned project notes and approved project files. The server retains its run directories and outputs.

When a server path changes, update this tree and the evidence entry in [logs.txt](logs.txt). Update the snapshot timestamp from the server observation and commit the notes together. [rules.txt](rules.txt)
