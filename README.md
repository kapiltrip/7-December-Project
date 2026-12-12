# 16×8 synchronous FIFO · RTL to GDSII

[Run the flow](docs/guides/handy-runbook.md#master-step-table) · [Design files](#design-files) · [Verified results](#verified-results) · [PVL395 submissions](#pvl395-submissions) · [Project records](#project-records)

`fifo16x8_m2` stores 16 words of 8 bits each. It uses one 20 ns clock and an active-low asynchronous reset. The implementation targets the Cadence 90 nm `gsclib090` standard cells with `gpdk090`.

## Guides

| Guide | Use it to |
| --- | --- |
| [Command runbook](docs/guides/handy-runbook.md) | Practice the flow in separate run folders. Check the [shell setup](docs/guides/handy-runbook.md#before-you-start) before copying commands. |
| [Simulation to GDSII](docs/guides/simulation-to-gdsii-guide.docx) | Open the saved runs in the GUI. Start on page 3 for MobaXterm and X11 setup or page 34 for the Tcl reference. |
| [Live server demo](docs/guides/live-server-demo-guide.docx) | Prepare a walkthrough on the college server. |

Earlier Word guides remain available in Git history. [RTL-to-GDSII runbook](https://github.com/kapiltrip/7-December-Project/blob/d6f4729049997414b8ca7597b7e6d42bc7e995f5/docs/guides/archive/rtl-to-gdsii-runbook.docx) · [Synthesis walkthrough](https://github.com/kapiltrip/7-December-Project/blob/d6f4729049997414b8ca7597b7e6d42bc7e995f5/docs/guides/archive/synthesis-walkthrough.docx)

## Design files

The [engineering tree](rtlKGD/) follows the college server's project layout. For example, the server path `pnr/scripts/placement.tcl` corresponds to [rtlKGD/pnr/scripts/placement.tcl](rtlKGD/pnr/scripts/placement.tcl) here. Run directories and tool databases stay on the server.

```text
RTL ──┬──► Simulation with the self-checking testbench
      ├──► Synthesis ──► Timing, equivalence and power checks
      └──► Scan insertion and ATPG
                  ↓
           Floorplan and placement
                  ↓
           Clock tree and routing
                  ↓
           Extraction and timing
                  ↓
           Physical verification
                  ↓
           Final ATPG and gate-level simulation
                  ↓
           GDSII release
```

| Stage | Source files and scripts |
| --- | --- |
| Inputs | [FIFO RTL](rtlKGD/rtl/fifo16x8_m2.v) · [Self-checking testbench](rtlKGD/tb/fifo16x8_m2_a_tb.v) · [Design settings](rtlKGD/config/design.tcl) · [Timing constraints](rtlKGD/constraints/) |
| Simulation and synthesis | [Simulation](rtlKGD/sim/scripts/) · [Synthesis and scan insertion](rtlKGD/synth/scripts/) · [Static timing](rtlKGD/sta/scripts/) · [Equivalence](rtlKGD/lec/scripts/) |
| Test and layout | [ATPG](rtlKGD/dft/scripts/) · [Place and route](rtlKGD/pnr/scripts/) · [Parasitic extraction](rtlKGD/extraction/scripts/) |
| Signoff and handoff | [Physical verification](rtlKGD/pv/scripts/) · [Release packaging](rtlKGD/release/scripts/release_17.tcl) |

## Verified results

The [3 December 2026 signoff report](reports/fifo16x8-signoff.md) covers the baseline used for the interim submission. The [6 December rerun](docs/records/directory-structure.md#physical-verification-and-release) produced a separate release, `release/fifo16x8_m2_20261206_01/`, on the college server.

| 6 December check | Recorded result |
| --- | --- |
| Physical verification | Zero DRC and ERC findings. LVS matched. |
| Worst setup and hold slack | +15.613 ns setup at the slow corner and +0.056 ns hold at the typical corner |
| Stuck-at ATPG | 100% coverage across 4,268 faults with 85 patterns. Both serial and parallel simulations passed. |
| Gate-level simulation | Passed at 1,880 ns with zero SDF errors |
| Release integrity | All 21 file hashes matched |

The [run log](docs/records/logs.txt) records the tools, inputs and checks for steps 15–17. The [clock tree comparison](reports/cts-timing-comparison.md) explains how the timing trials changed the layout.

## PVL395 submissions

| Material | Files |
| --- | --- |
| Interim report | [PDF](PVL395/interim/report.pdf) · [Editable Word report](PVL395/interim/report.docx) |
| Interim presentation | [PowerPoint slides](PVL395/interim/presentation.pptx) |
| College format | [Report standards](PVL395/standards.txt) · [Report template](PVL395/templates/interim-report.pdf) · [Presentation template](PVL395/templates/interim-presentation.pptx) |

[PVL395/final/](PVL395/final/) is reserved for the final submission.

## Project records

| Record | Purpose |
| --- | --- |
| [Current status](docs/records/CleanContext.txt) | Latest milestone, evidence and next action |
| [Directory map](docs/records/directory-structure.md) | Local folders, server paths, run IDs and checkpoints |
| [Environment](docs/records/InformationAndLocations.txt) | Tool versions, libraries and location references |
| [Server log](docs/records/logs.txt) | Chronological run history and release checksums |
| [Baseline plan](docs/planning/suggestion.md) and [recommendations](docs/planning/recommendations.md) | Original plan and follow-up experiments |
| [Project rules](rules.txt) and [working instructions](AGENTS.md) | Source protection, server scope and record updates |

Local evidence stays in `exports/runs/<stage>/<run_id>/` and `exports/screenshots/`. Private access notes stay in `.local/`. Both folders are excluded from Git.
