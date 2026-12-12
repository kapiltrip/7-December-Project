// Compile 90 nm gsclib090 typical.v into a Tessent ATPG cell library (.mdt)
add models -all
set system mode translation
run
write library gsclib090_typical.mdt -replace
exit -discard
