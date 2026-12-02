# 7 December Project

A Cadence RTL-to-GDSII project starting with the synchronous 16×8 FIFO `fifo16x8_m2`. The self-checking Xcelium simulation passed on 1 December 2026. Genus verified the 90 nm synthesis setup on 2 December. Mapping is next. [CleanContext.txt](CleanContext.txt) · [Synthesis setup and launch command](directory-structure.md#starting-the-90-nm-synthesis-run)

## Project notes

| File | Use |
| --- | --- |
| [rules.txt](rules.txt) | Shared-server boundaries, approvals, run evidence, and the server-to-GitHub update procedure |
| [CleanContext.txt](CleanContext.txt) | Current milestone, last recorded result, blockers, and next action |
| [directory-structure.md](directory-structure.md) | Latest recorded server paths and the status of each stage |
| [InformationAndLocations.txt](InformationAndLocations.txt) | Environment, tool inventory, PDK references, and local access instructions |
| [logs.txt](logs.txt) | Append-only history of server changes and runs |
| [suggestion.md](suggestion.md) | Work plan for the FIFO baseline and first experiments |
| [recommendations.md](recommendations.md) | Further improvements to verification, reproducibility, and reporting |

## Updating the project

After an authorized server change, check the affected paths and results, update the local notes, and push the corresponding commit to GitHub in the same work session. The initial directory snapshot comes from the saved 30 November server log. Refresh it against the live server on the next connection. [rules.txt](rules.txt) · [directory-structure.md](directory-structure.md)

The initial checkout keeps the original access notes and raw server history in the Git-ignored `.local/` directory. The local `ReportsFormat/` folder is available for report templates.

The working folder is named `3decProj`. [GitHub repository](https://github.com/kapiltrip/7-December-Project)
