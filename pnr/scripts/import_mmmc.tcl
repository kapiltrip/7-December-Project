# Innovus reads this file during init_design, with the current directory in work/.
set inputs [file normalize ../inputs]

create_library_set -name lib_typ \
    -timing [list [file join $inputs lib typical.lib]]
create_rc_corner -name rc_typ -T 25 \
    -cap_table [file join $inputs lib gpdk090.lef.extended.CapTbl] \
    -qx_tech_file [file join $inputs lib gpdk090_9l.tch]
create_delay_corner -name delay_typ -library_set lib_typ -rc_corner rc_typ
create_constraint_mode -name functional \
    -sdc_files [list [file join $inputs constraints fifo16x8_m2_scan.sdc]]
create_analysis_view -name func_typ -constraint_mode functional -delay_corner delay_typ
set_analysis_view -setup {func_typ} -hold {func_typ}
