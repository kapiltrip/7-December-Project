# Project directory structure

[Project index](README.md) · [Server log](logs.txt)

## College server

**Latest recorded state** · 30 November 2026, 19:56 IST. The tree combines the directories recorded in the 19:31 creation entry with the subsequent source copies and RTL simulation artifacts. Paths are relative to the `rtlKGD/` project root. The next server session will verify this snapshot against the live directory. [logs.txt](logs.txt)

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
    └── fifo16x8_m2_tb.v
```

| Stage | Recorded state |
| --- | --- |
| RTL and testbench | Source copies verified by checksum |
| RTL simulation | Pass recorded with waveform and run log in `sim/rtl/` |
| Synthesis | Run folders created. Config, SDC, and Genus Tcl are pending |
| Equivalence, place and route, extraction, timing, physical verification, and release | Stage folders created. Results are pending in the saved record |

## Local workspace and GitHub

The [README](README.md) lists the tracked notes. The initial local folder also contains `ReportsFormat/` for templates and `.local/` for the preserved private notes. The GitHub tree represents the versioned project notes and approved project files. The server retains its run directories and outputs.

When a server path changes, update this tree and the evidence entry in [logs.txt](logs.txt). Update the snapshot timestamp from the server observation and commit the notes together. [rules.txt](rules.txt)
