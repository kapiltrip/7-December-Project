# 7 December Project

A Cadence RTL-to-GDSII project for the synchronous 16×8 FIFO `fifo16x8_m2`. The 20 ns implementation passed DRC, LVS, ERC, extracted timing, functional gate-level simulation, and serial and parallel ATPG pattern simulation. The verified GDSII and reports are in the college-server release. [Signoff report](reports/fifo16x8-signoff.md) · [CleanContext.txt](CleanContext.txt)

## Project notes

| File | Use |
| --- | --- |
| [rules.txt](rules.txt) | Shared-server boundaries, approvals, run evidence, and the server-to-GitHub update procedure |
| [CleanContext.txt](CleanContext.txt) | Current milestone, last recorded result, blockers, and next action |
| [directory-structure.md](directory-structure.md) | Latest recorded server paths and the status of each stage |
| [InformationAndLocations.txt](InformationAndLocations.txt) | Environment, tool inventory, PDK references, and local access instructions |
| [logs.txt](logs.txt) | Append-only history of server changes and runs |
| [cts-timing-comparison.md](cts-timing-comparison.md) | Clock topology, timing trials, buffer changes and geometry findings |
| [fifo16x8-signoff.md](reports/fifo16x8-signoff.md) | DRC, LVS, ERC, final timing and verification results, and release paths |
| [FIFO 16x8 Synthesis Walkthrough.docx](ReportFiles/FIFO%2016x8%20Synthesis%20Walkthrough.docx) | Generic synthesis through the unplaced Innovus checkpoint. Includes the timing and area sweep, formal equivalence, pre-layout power, DFT, ATPG, handoff, complete scripts, and run evidence. |
| [RTL to GDSII Interim Report.docx](ReportFiles/RTL%20to%20GDSII%20Interim%20Report.docx) | PVL395 report with implementation methods, results and figure evidence. See the [report standards](ReportFiles/standards.txt) for formatting. |
| [suggestion.md](suggestion.md) | Work plan for the FIFO baseline and first experiments |
| [recommendations.md](recommendations.md) | Further improvements to verification, reproducibility, and reporting |

## Updating the project

After an authorized server change, check the affected paths and results, update the local notes, and push the corresponding commit to GitHub in the same work session. The initial directory snapshot comes from the saved 30 November server log. Refresh it against the live server on the next connection. [rules.txt](rules.txt) · [directory-structure.md](directory-structure.md)

The initial checkout keeps the original access notes and raw server history in the Git-ignored `.local/` directory. The local `ReportsFormat/` folder is available for report templates.

The working folder is named `3decProj`. [GitHub repository](https://github.com/kapiltrip/7-December-Project)
