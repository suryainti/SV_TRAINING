// Chapter 07 — SystemVerilog Interfaces : Exercise Solutions

// ============================================================
// Task 1 & Task 2 — bus_if with modports
// ============================================================
interface bus_if (input logic clk);
  logic       valid;
  logic [7:0] data;
  logic       ready;

  // Driver modport: drives valid and data, samples ready
  modport drv_mp (
    output valid,
    output data,
    input  ready,
    input  clk
  );

  // Monitor modport: passively observes all signals
  modport mon_mp (
    input valid,
    input data,
    input ready,
    input clk
  );
endinterface

// ============================================================
// Debug Challenge — Fixed interface (input logic clk)
// ============================================================
interface intf (input logic clk);   // Fixed: added "input logic"
  logic a;
  modport mp (input a, input clk);
endinterface

// ============================================================
// Simple DUT to demonstrate interface usage
// ============================================================
module simple_dut (bus_if.drv_mp intf_port);
  // Echo: when valid is high, pulse ready
  always_ff @(posedge intf_port.clk) begin
    intf_port.ready <= intf_port.valid;
  end
endmodule

// ============================================================
// Testbench driving via drv_mp, monitoring via mon_mp
// ============================================================
module ch07_top;
  logic clk = 0;
  always #5 clk = ~clk;

  bus_if bif (.clk(clk));

  simple_dut dut (.intf_port(bif.drv_mp));

  initial begin
    bif.valid = 0;
    bif.data  = 8'h00;
    @(posedge clk);

    // Drive a few transactions
    bif.valid = 1; bif.data = 8'hAB; @(posedge clk);
    bif.valid = 1; bif.data = 8'hCD; @(posedge clk);
    bif.valid = 0; bif.data = 8'h00; @(posedge clk);
    @(posedge clk);

    $display("Final: valid=%b data=0x%0h ready=%b",
             bif.mon_mp.valid, bif.mon_mp.data, bif.mon_mp.ready);
    $finish;
  end
endmodule
