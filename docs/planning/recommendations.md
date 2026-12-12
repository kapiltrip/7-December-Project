# Further recommendations for the RTL-to-GDSII project

[Strengthen the baseline](#strengthen-the-baseline) · [Make comparisons repeatable](#make-comparisons-repeatable) · [Keep the system manageable](#keep-the-system-manageable)

## Strengthen the baseline

1. **Make the revised testbench recoverable.** The 19:49 entry gives its checksum and three changes from Lab 5. Store an approved copy or a revision reference that resolves to those exact bytes. A future rerun can then check the input identity before launching Xcelium. [logs.txt](../records/logs.txt)
2. **Make simulation success explicit.** The saved log records a pass and waveform checks. For later authorized testbench work, review coverage for pointer wraparound, reset during activity, and simultaneous read/write at full or empty according to the FIFO specification. Use data-order checks and a detectable failure result when the run becomes a regression.
3. **Review constraints before optimizing.** Record the clock target, I/O assumptions, and library corner with any timing summary. Review unconstrained paths and confirm the design's reset timing assumptions with the applicable tool documentation before using timing results to judge a design change.

## Make comparisons repeatable

- Keep a short record for each run with the run ID, design revision, input hashes, tool versions, constraints and library corner, upstream artifact, and measured result. Start with the existing log fields. A small machine-readable manifest can come later if manual comparisons become frequent. [rules.txt](../../rules.txt)
- Treat a clock-period sweep as a series of separate runs. Record the requested period and measured slack for each, with the same comparison stage and units. Compare power when the activity assumptions and analysis setup are known.
- Record an equivalence or timing failure next to the affected artifact. Link the issue and the rerun that resolved it so a later stage can choose the right input.

## Keep the system manageable

- Use the existing config, constraint, script, and run folders. Preserve the approved baseline and the evidence behind important results. Keep intermediate outputs within the lab's storage policy.
- Recheck the tool inventory when a stage first uses it. The Xcelium result confirms one checkout. Verify Genus and later tools independently and record the observed versions, library files, and setup in the environment reference. [InformationAndLocations.txt](../records/InformationAndLocations.txt)
- On the first reconnect, compare the live directory tree against the saved snapshot and resolve any changes in the status and log in the same Git commit. [directory-structure.md](../records/directory-structure.md) · [rules.txt](../../rules.txt)
