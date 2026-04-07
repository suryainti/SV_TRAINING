$top_sv = @"
`include \"uvm_macros.svh\"
import uvm_pkg::*;
import crc_pkg::*;

module top;

    bit clk;
    bit rst_n;

    // Clock generation
    always #5 clk = ~clk;

    // Interface
    router_if vif(clk);

    // DUT
    router_4p dut (
        .clk(clk),
        .rst_n(rst_n),
        .valid_in(vif.valid_in),
        .data_in(vif.data_in),
        .last_in(vif.last_in),
        .valid_out(vif.valid_out),
        .data_out(vif.data_out),
        .last_out(vif.last_out)
    );

    // Assertions
    router_assertions assertions(vif);

    initial begin
        clk = 0;
        rst_n = 0;
        vif.valid_in = 0;
        vif.last_in  = 0;

        repeat (5) @(posedge clk);
        rst_n = 1;
    end

    initial begin
        uvm_config_db#(virtual router_if)::set(null, "*", "vif", vif);
        run_test();
    end

endmodule
"@
Write-File "$root\uvm_tb\top\top.sv" $top_sv

$compile_f = @"
+incdir+rtl
+incdir+uvm_tb
+incdir+uvm_tb/pkt
+incdir+uvm_tb/seq
+incdir+uvm_tb/seqr
+incdir+uvm_tb/drv
+incdir+uvm_tb/mon
+incdir+uvm_tb/agent
+incdir+uvm_tb/scb
+incdir+uvm_tb/cov
+incdir+uvm_tb/env
+incdir+uvm_tb/test
+incdir+uvm_tb/top

rtl/crc_pkg.sv
rtl/router_if.sv
rtl/router_4p.sv
rtl/router_assertions.sv

uvm_tb/pkt/router_pkt.sv
uvm_tb/seq/router_seq.sv
uvm_tb/seq/router_gen_seq.sv
uvm_tb/seq/router_vseq.sv
uvm_tb/seqr/router_sequencer.sv
uvm_tb/seqr/router_vseqr.sv
uvm_tb/drv/router_driver.sv
uvm_tb/mon/router_in_monitor.sv
uvm_tb/mon/router_out_monitor.sv
uvm_tb/agent/router_agent.sv
uvm_tb/scb/router_scoreboard.sv
uvm_tb/cov/router_cov.sv
uvm_tb/env/router_env.sv
uvm_tb/test/router_base_test.sv
uvm_tb/test/router_smoke_test.sv
uvm_tb/test/router_rand_test.sv
uvm_tb/test/router_crc_error_test.sv
uvm_tb/test/router_back2back_test.sv
uvm_tb/test/router_reset_midpacket_test.sv
uvm_tb/test/router_len_corner_test.sv
uvm_tb/top/top.sv
"@
Write-File "$root\scripts\compile.f" $compile_f

$run_regression = @"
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

for t in \"\${tests[@]}\"
do
    echo \"Running \$t\"
    vsim -c -do \"run -all; quit\" +UVM_TESTNAME=\$t top > logs/\$t.log
done

echo \"Regression complete.\"
"@
Write-File "$root\scripts\run_regression.sh" $run_regression
