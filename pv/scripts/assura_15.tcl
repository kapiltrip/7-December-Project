# tclsh. Start in the physical verification run's work directory.
proc read_file {path} {
    set channel [open $path r]
    set text [read $channel]
    close $channel
    return $text
}

proc write_file {path text} {
    set channel [open $path w]
    puts $channel $text
    close $channel
}

set work [pwd]
if {[file tail $work] ne "work"} {
    error "Start in the physical verification work directory"
}
foreach dir {drc cdl lvs_erc} {
    if {[file exists $dir]} {
        error "Use a fresh Assura work area. $dir already exists."
    }
}
file mkdir drc cdl lvs_erc ../reports
set gds [file normalize ../outputs/fifo16x8_m2.gds]
set kit [file normalize ../inputs/assura]
set erc_deck [file normalize ../inputs/extract_erc.rul]

write_file drc/fifo_drc.rsf [format {
avParameters(
  ?inputLayout ("gds2" "%s")
  ?cellName "fifo16x8_m2"
  ?rulesFile "%s/drc.rul"
  ?runName "fifo_drc"
  ?workingDirectory "%s/drc"
  ?flagNon45 t
  ?flagOffGrid .005
  ?userUnits "micron"
  ?textPriOnly nil
  ?joinPins top
  ?modifyHierarchy nil
  ?avrpt t
)
avDRC()
} $gds $kit $work]

cd drc
exec assura fifo_drc.rsf > assura.console.log 2>@1
if {![regexp -line {^Total[ \t]+errors:[ \t]+0[ \t]+0[ \t]*$} [read_file assura.console.log]]} {
    error "Assura DRC needs review in work/drc/assura.console.log"
}

cd ../cdl
exec v2cdl -v ../../outputs/fifo16x8_m2_pg.v -o fifo16x8_m2.cdl \
    -eem -s0 VSS -s1 VDD -a {[]} -s ../../inputs/all_pgpins.spi > v2cdl.console.log 2>@1

cd ../lvs_erc
write_file fifo_lvs.rsf [format {
avParameters(
  ?inputLayout ("gds2" "%s")
  ?cellName "fifo16x8_m2"
  ?rulesFile "%s"
  ?runName "fifo_lvs"
  ?workingDirectory "%s/lvs_erc"
  ?ercSetPwr ("VDD")
  ?ercSetGnd ("VSS")
  ?avrpt t
)
load("%s/compare.rul")
load("%s/LVSinclude.rsf")
avCompareRules(
  schematic(netlist(cdl "../cdl/fifo16x8_m2.cdl"))
)
avLVS()
} $gds $erc_deck $work $kit $kit]

exec assura fifo_lvs.rsf > assura.console.log 2>@1
if {![regexp -line {^Schematic and Layout Match[ \t]*$} [read_file fifo_lvs.cls]]} {
    error "LVS did not report a match"
}
foreach report {fifo_lvs.pck fifo_lvs.pcd} {
    set results [regexp -all -inline -line \
        {^; (?:NET|DEV):.* : ([0-9]+) errors[ \t]*$} [read_file $report]]
    if {[llength $results] != 14} {
        error "Expected seven ERC checks in $report"
    }
    foreach {line errors} $results {
        if {$errors != 0} {
            error "ERC finding in $report: $line"
        }
    }
}
cd $work
set gds_hash [lindex [exec sha256sum -- $gds] 0]
write_file ../reports/assura_pass.rpt \
    "Assura DRC zero errors, LVS matched, ERC zero errors in seven rules per report.\nGDS SHA256 $gds_hash"
