# Project directory structure

[Project index](README.md) · [Server log](logs.txt)

## College server

**Latest recorded state** · 1 December 2026, 17:05 IST (verified live against the server `rtlKGD/` directory). Paths are relative to the `rtlKGD/` project root. [logs.txt](logs.txt)

```text
rtlKGD/
├── config/
├── constraints/
├── extraction/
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
│   │   └── baseline/
│   │       ├── outputs/
│   │       └── reports/
│   └── scripts/
└── tb/
    ├── fifo16x8_m2_a_tb.v
    └── fifo16x8_m2_tb.v
```

| Stage | Recorded state |
| --- | --- |
| RTL and testbench | `rtl/fifo16x8_m2.v` unchanged and `tb/fifo16x8_m2_a_tb.v` added; all copies verified by SHA-256 (baseline `tb/fifo16x8_m2_tb.v` preserved) |
| RTL simulation | Self-checking Xcelium PASS (`rtl_selfcheck_20261201`, 1880 ns, VCD + log in `sim/rtl/rtl_selfcheck_20261201/`); 2026-11-30 baseline preserved in `sim/rtl/` |
| Synthesis | Run folders created. Config, SDC, and Genus Tcl are pending |
| Equivalence, place and route, extraction, timing, physical verification, and release | Stage folders created. Results are pending in the saved record |

## Local workspace and GitHub

The [README](README.md) lists the tracked notes. The initial local folder also contains `ReportsFormat/` for templates and `.local/` for the preserved private notes. The GitHub tree represents the versioned project notes and approved project files. The server retains its run directories and outputs.

When a server path changes, update this tree and the evidence entry in [logs.txt](logs.txt). Update the snapshot timestamp from the server observation and commit the notes together. [rules.txt](rules.txt)
