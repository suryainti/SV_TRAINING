#!/bin/bash

tests=(
    router_smoke_test
    router_rand_test
    router_crc_error_test
    router_back2back_test
    router_reset_midpacket_test
    router_len_corner_test
)

mkdir -p logs

for t in \"\\"
do
    echo \"Running \\"
    vsim -c -do \"run -all; quit\" +UVM_TESTNAME=\ top > logs/\.log
done

echo \"Regression complete.\"
