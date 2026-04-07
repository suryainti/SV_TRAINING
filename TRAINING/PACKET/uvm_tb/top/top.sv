include \"uvm_macros.svh\"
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
