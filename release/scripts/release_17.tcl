# tclsh release_17.tcl <physical-verification-run> <final-ATPG-run> <new-release-dir>
if {$argc != 3} {
    error "Supply the physical verification run, final ATPG run, and new release directory"
}
lassign $argv pv test release
set pv [file normalize $pv]
set test [file normalize $test]
set release [file normalize $release]
set timing [file join $pv work timing]
set final_netlist $pv/outputs/fifo16x8_m2_routed.v

if {[file exists $release]} {
    error "Release directory already exists: $release"
}
if {[catch {exec cmp -s -- $final_netlist $test/inputs/netlist/fifo16x8_m2_scan.v}] ||
    [catch {exec cmp -s -- $timing/outputs/fifo16x8_m2_postfill_typical.sdf \
        $test/inputs/sdf/fifo16x8_m2_scan.sdf}]} {
    error "The GLS and ATPG inputs must match the final netlist and nominal SDF"
}
set gds_hash [lindex [exec sha256sum -- $pv/outputs/fifo16x8_m2.gds] 0]
set proof [open $pv/reports/assura_pass.rpt r]
set assura_result [read $proof]
close $proof
if {[lsearch -exact [split $assura_result \n] "GDS SHA256 $gds_hash"] < 0} {
    error "The GDSII checksum differs from the Assura-verified layout"
}
set setup $timing/reports/setup/filled_setup.summary.gz
set hold $timing/reports/hold/filled_hold_hold.summary.gz
foreach summary [list $setup $hold] {
    set report [exec gzip -cd -- $summary]
    if {![regexp {WNS \(ns\):\s*\|\s*([-+.0-9]+)} $report -> wns] ||
        ![regexp {TNS \(ns\):\s*\|\s*([-+.0-9]+)} $report -> tns] ||
        $wns < 0 || $tns != 0 ||
        ![regexp {Violating Paths:\s*\|\s*0\s*\|\s*0\s*\|\s*0\s*\|} $report]} {
        error "Timing violations or missing metrics in $summary"
    }
}
set setup_text [exec gzip -cd -- $setup]
foreach limit {max_cap max_tran max_fanout max_length} {
    set zero [format {\|\s*%s\s*\|\s*0\s+\(0\)\s*\|\s*[0.]+\s*\|\s*0\s+\(0\)\s*\|} $limit]
    if {![regexp $zero $setup_text]} {
        error "Review the $limit line in final setup timing"
    }
}

set files [list \
    $pv/outputs/fifo16x8_m2.gds fifo16x8_m2.gds \
    $final_netlist netlists/fifo16x8_m2_routed.v \
    $pv/outputs/fifo16x8_m2_pg.v netlists/fifo16x8_m2_pg.v \
    $pv/work/cdl/fifo16x8_m2.cdl netlists/fifo16x8_m2.cdl \
    $test/outputs/fifo16x8_m2_stuck.stil atpg/fifo16x8_m2_stuck.stil \
    $pv/reports/assura_pass.rpt reports/assura_pass.rpt \
    $pv/work/drc/fifo_drc.sum reports/drc_summary.rpt \
    $pv/work/lvs_erc/fifo_lvs.cls reports/lvs_summary.rpt \
    $pv/work/lvs_erc/fifo_lvs.pck reports/erc_nets.pck \
    $pv/work/lvs_erc/fifo_lvs.pcd reports/erc_devices.pcd \
    $test/reports/atpg_statistics.rpt reports/atpg_statistics.rpt \
    $test/reports/scan_cells.rpt reports/scan_cells.rpt \
    $test/reports/xcelium_pass.rpt reports/xcelium_pass.rpt \
    $timing/reports/coverage.rpt reports/sta_coverage.rpt \
    $setup reports/sta_setup.summary.gz \
    $hold reports/sta_hold.summary.gz]
foreach suffix {typical.spef slow.spef fast.spef postfill.sdf postfill_typical.sdf} {
    set name fifo16x8_m2_$suffix
    lappend files $timing/outputs/$name timing/$name
}

set staging "${release}.[pid].tmp"
if {[file exists $staging]} {
    error "Temporary release path already exists"
}
set packaged {}
foreach {source destination} $files {
    if {![file isfile $source] || [file size $source] == 0} {
        error "Missing release input $source"
    }
}
foreach {source destination} $files {
    set copy [file join $staging $destination]
    file mkdir [file dirname $copy]
    file copy $source $copy
    lappend packaged $destination
}
cd $staging
set manifest [open SHA256SUMS w]
puts $manifest [exec sha256sum -- {*}[lsort $packaged]]
close $manifest
exec sha256sum -c --quiet SHA256SUMS
cd [file dirname $release]
exec mv -T -n -- $staging $release
if {[file exists $staging]} {
    error "Another process created the release directory"
}
puts "Verified release at $release"
