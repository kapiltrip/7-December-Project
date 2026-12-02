# Project directory structure

[Project index](README.md) · [Server log](logs.txt) · [Synthesis file locations](#synthesis-file-locations) · [Starting synthesis](#starting-the-90-nm-synthesis-run)

## College server

**Latest recorded state** · The synthesis paths and FIFO inputs were checked live on 2 December 2026 at 09:31 IST. The other stages follow the 1 December snapshot. Paths are relative to `rtlKGD/`. [logs.txt](logs.txt)

```text
rtlKGD/
├── config/
│   └── design.tcl
├── constraints/
│   └── fifo16x8.sdc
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
│   │       └── work/
│   │           ├── preflight/        Checked SDC, clocks, timing intent, and elaboration
│   │           └── preflight.console.log
│   └── scripts/
│       └── synth.tcl
└── tb/
    ├── fifo16x8_m2_a_tb.v
    └── fifo16x8_m2_tb.v
```

| Stage | Recorded state |
| --- | --- |
| RTL and testbench | `rtl/fifo16x8_m2.v` unchanged and `tb/fifo16x8_m2_a_tb.v` added; all copies verified by SHA-256 (baseline `tb/fifo16x8_m2_tb.v` preserved) |
| RTL simulation | Self-checking Xcelium PASS (`rtl_selfcheck_20261201`, 1880 ns, VCD + log in `sim/rtl/rtl_selfcheck_20261201/`); 2026-11-30 baseline preserved in `sim/rtl/` |
| Synthesis | 90 nm setup files present and verified in Genus. Preflight passed with zero timing-intent findings. Mapping is pending |
| Equivalence, place and route, extraction, timing, physical verification, and release | Stage folders created. Results are pending in the saved record |

## Synthesis file locations

The 90 nm Genus preflight used `synth/runs/syn_genus_20261202_02/`. Its staged RTL matches the passing Xcelium run. The earlier 45 nm preflight is in `syn_genus_20261202_01/`. The Genus help probe from that session also generated `genus.cmd` and `genus.log` at the project root.

| Server path | Contents |
| --- | --- |
| `config/design.tcl` | Top module, FIFO dimensions, 20 ns clock target, and selected 90 nm Liberty checksum |
| `constraints/fifo16x8.sdc` | Clock and provisional input and output timing, input slew, output load, and reset release assumptions |
| `synth/scripts/synth.tcl` | Genus elaboration, timing checks, synthesis, mapping, and exports |
| `synth/runs/syn_genus_20261202_02/inputs/` | Verified input copies, the 90 nm Liberty link, and checksums |
| `synth/runs/syn_genus_20261202_02/work/` | Genus logs, checked SDC, and preflight reports |
| `synth/runs/syn_genus_20261202_02/reports/` | Created when mapping starts. Holds timing, area, and design checks |
| `synth/runs/syn_genus_20261202_02/outputs/` | Created when mapping starts. Holds `fifo16x8_m2_mapped.v` and `fifo16x8_m2_mapped.sdc` on success |

## Starting the 90 nm synthesis run

From the college server project root in Bash, check the staged inputs and start Genus.

```bash
cd synth/runs/syn_genus_20261202_02/work &&
    (cd ../inputs && sha256sum -c SHA256SUMS) &&
    env FIFO_PREFLIGHT=0 /bin/csh -f -c 'source ~/cshrc_cad; genus -abort_on_error -batch -no_gui -disable_user_startup -log genus -files ../inputs/synth/scripts/synth.tcl'
```

Check for `FIFO_SYNTHESIS_COMPLETE` in the Genus output, then review the mapped design checks, timing intent, timing, and area reports.

## Local workspace and GitHub

The [README](README.md) lists the tracked notes. The initial local folder also contains `ReportsFormat/` for templates and `.local/` for the preserved private notes. The GitHub tree represents the versioned project notes and approved project files. The server retains its run directories and outputs.

When a server path changes, update this tree and the evidence entry in [logs.txt](logs.txt). Update the snapshot timestamp from the server observation and commit the notes together. [rules.txt](rules.txt)
