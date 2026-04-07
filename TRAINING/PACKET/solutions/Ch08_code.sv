// Chapter 08 — SystemVerilog Assertions (SVA) : Exercise Solutions

module ch08_sva_demo (
    input  logic       clk,
    input  logic       valid,
    input  logic       ready,
    input  logic [7:0] data
);

  // ============================================================
  // Task 1 — Concurrent property: valid |-> ##1 ready
  // ============================================================
  property p_valid_ready;
    @(posedge clk) valid |-> ##1 ready;
  endproperty

  a_valid_ready: assert property (p_valid_ready)
    else $error("[SVA] Protocol violation: valid was high but ready not seen next cycle");

  // Cover property to track how often valid fires
  c_valid_ready: cover property (p_valid_ready);

  // ============================================================
  // Task 2 — Immediate assertion: data != 8'hFF
  // ============================================================
  always @(posedge clk) begin
    a_data_not_ff: assert (data !== 8'hFF)
      else $error("[SVA] Illegal value: data == 8'hFF detected");
  end

  // ============================================================
  // Debug Challenge — Fixed assert property syntax
  // ============================================================
  // Fixed: was "assert property @(posedge clk) a |-> b;"
  //        parentheses must wrap the entire property expression
  logic a, b;
  a_debug_fixed: assert property (@(posedge clk) a |-> b)
    else $error("[SVA] Debug fix: a was high but b did not follow");

endmodule

// ============================================================
// Testbench to drive the SVA module
// ============================================================
module ch08_top;
  logic       clk   = 0;
  logic       valid = 0;
  logic       ready = 0;
  logic [7:0] data  = 8'h00;

  always #5 clk = ~clk;

  ch08_sva_demo dut (.*);

  initial begin
    // Scenario 1: valid high, ready follows — PASS
    @(posedge clk); valid = 1; data = 8'hAA;
    @(posedge clk); ready = 1; valid = 0;
    @(posedge clk); ready = 0;

    // Scenario 2: valid high, ready NOT following — FAIL expected
    @(posedge clk); valid = 1; data = 8'hBB;
    @(posedge clk); valid = 0; ready = 0;  // ready stays low -> assertion fires
    @(posedge clk);

    // Scenario 3: illegal data value — FAIL expected
    @(posedge clk); data = 8'hFF;
    @(posedge clk); data = 8'h00;

    #20 $finish;
  end
endmodule
