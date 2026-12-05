# Reuse the approved pre-layout setup and isolate the early check types.
source [file join [file dirname [file normalize [info script]]] sta_pre_layout.tcl]

report_timing -check_type hold -max_paths 10 > register_hold.rpt
report_timing -check_type removal -max_paths 1 > reset_removal.rpt
