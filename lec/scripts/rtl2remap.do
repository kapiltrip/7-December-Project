set dofile abort exit

read library ../inputs/typical.lib -liberty -both
read design ../inputs/fifo16x8_m2.v -verilog2k -root fifo16x8_m2 -golden
read design ../inputs/fifo16x8_m2_mapped.v -verilog2k -root fifo16x8_m2 -revised
report design data

set system mode lec
add compared points -all
compare

report compare data -summary
report unmapped points -summary -golden
report unmapped points -summary -revised
report verification -verbose
exit -force
