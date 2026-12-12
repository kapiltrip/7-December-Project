# Work plan for the FIFO baseline

[Baseline inputs](#baseline-inputs) · [First synthesis run](#first-synthesis-run) · [Layout and signoff](#layout-and-signoff) · [Clock tree topology](#clock-tree-topology) · [Scaling the project](#scaling-the-project)

The 16×8 FIFO is the first baseline. Bring `fifo16x8_m2` through the full flow once, with enough evidence to repeat each stage and explain any difference in a later run. The current starting point is the recorded Xcelium pass. [CleanContext.txt](../records/CleanContext.txt)

## Baseline inputs

- Preserve the original RTL and identify the exact revised testbench used in the passing run. The log already has the two SHA-256 checksums for verification. Save the modified testbench as a reproducible project input when authorized. [logs.txt](../records/logs.txt)
- Reconcile the recorded server directory and verify the Genus executable, library paths, and license on reconnection. Use the saved layout to guide the check. [directory-structure.md](../records/directory-structure.md)
- Update the project notes as work happens. Keep the current decision and blocker in the status file, environment changes in the location reference, and server activity in the append-only log. Move the password to the college-approved credential store when available and keep a retrieval reference in the private access notes. [rules.txt](../../rules.txt)

## First synthesis run

| Planned file | Record |
| --- | --- |
| `config/design.tcl` | Top module, RTL input list, design parameters, and selected library references |
| `constraints/fifo16x8.sdc` | Clock target and applicable I/O delays and other timing assumptions |
| `synth/scripts/synth.tcl` | Genus steps, expected input locations, and report and netlist exports |

Choose the initial clock period from the project goal and record its units and rationale. Verify the intended clock and constraint coverage. Save the mapped netlist, exported constraints, timing report, and area report in the baseline run. Review errors, warnings, and unconstrained paths before carrying the netlist forward.

## Layout and signoff

1. Check the synthesized netlist against RTL with Conformal. Capture the equivalence result and the exact netlist used.
2. Take the verified netlist through Innovus floorplanning, placement, clock tree synthesis, and routing. Save the checkpoints, selected layout images, and stage reports under the run ID.
3. Extract parasitics and run post-route timing with the recorded analysis corners. Run gate-level simulation and physical verification as required for the project. Record DRC and LVS outcomes and assemble the reviewed GDSII release and evidence. [Cadence RTL-to-GDSII Flow](https://www.cadence.com/en_US/home/training/all-courses/86136.html) · [Maven Silicon VLSI PD Curriculum](https://www.maven-silicon.com/physical-design-and-verification-course/)

### Clock tree topology

An H-tree distributes the clock through symmetric horizontal and vertical branches. An X-tree uses diagonal branches. Both use symmetry to balance clock arrival times. [Friedman, *Clock Distribution Networks in Synchronous Digital Integrated Circuits*, Fig. 13](https://hajim.rochester.edu/ece/sites/friedman/papers/ProIEEE.pdf#page=9)

For the 20 ns FIFO baseline, use Innovus CCOpt-CTS to synthesize a buffered tree from the 146 placed clock sinks. Inspect the routed branches and record sink coverage, skew, insertion delay, and clock slew. [Innovus User Guide, p. 497](https://qn1-next.xuetangonline.com/17315629791804.pdf#page=497)

## Scaling the project

- Run the next experiment in its own run folder. Change one variable, such as the clock target, while holding the sources and library corner fixed. Use the same run ID across stage folders and notes.
- Compare the target period, worst slack, total negative slack, and area at the same flow stage. Include units and the analysis corner alongside the values.
- After a second design works, move the demonstrated common flow steps into shared Tcl. Keep each design's source list, parameters, and timing assumptions with its config.
- Start the report with a one-page template in `PVL395/templates/`. Include the objective, run ID, configuration, measured results, and a few waveform or layout images linked to their evidence.
