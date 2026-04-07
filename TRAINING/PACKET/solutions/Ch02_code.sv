// Chapter 02 — Verilog Refresher : Exercise Solutions

// ============================================================
// Task 1 — 4-bit AND gate module
// ============================================================
module and4bit (
    input  logic [3:0] a,
    input  logic [3:0] b,
    output logic [3:0] y
);
  assign y = a & b;
endmodule

// ============================================================
// Task 2 — Testbench to toggle inputs
// ============================================================
module tb_and4bit;
  logic [3:0] a, b, y;

  and4bit dut (
    .a(a),
    .b(b),
    .y(y)
  );

  initial begin
    $display("time  a        b        y");
    a = 4'b0000; b = 4'b0000; #10;
    $display("%4t  %b  %b  %b", $time, a, b, y);

    a = 4'b1010; b = 4'b1100; #10;
    $display("%4t  %b  %b  %b", $time, a, b, y);

    a = 4'b1111; b = 4'b1111; #10;
    $display("%4t  %b  %b  %b", $time, a, b, y);

    a = 4'b0101; b = 4'b1010; #10;
    $display("%4t  %b  %b  %b", $time, a, b, y);

    $finish;
  end
endmodule

// ============================================================
// Debug Challenge — Fixed always block (@ operator restored)
// ============================================================
// Supporting module to show the fix in context
module debug_ff (
    input  logic clk,
    input  logic b,
    output logic a
);
  // Fixed: added @(posedge clk) and changed to non-blocking assignment
  always @(posedge clk)
    a <= b;
endmodule
