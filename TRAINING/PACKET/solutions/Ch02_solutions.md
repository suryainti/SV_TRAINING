# Chapter 02 — Verilog Refresher : Solutions

## Conceptual Questions

### Q1: What is the difference between blocking and non-blocking assignments?
**Answer:** A **blocking assignment** (`=`) executes sequentially — the next statement in the always block waits until this assignment completes. A **non-blocking assignment** (`<=`) schedules the right-hand-side evaluation immediately but defers the update to the end of the time step, allowing all RHS values to be captured before any LHS is updated. Non-blocking assignments model synchronous flip-flop behaviour correctly; blocking assignments are used for combinational logic or procedural sequential code.

### Q2: When do you use always @(*)?
**Answer:** `always @(*)` (or `always_comb` in SystemVerilog) is used for **combinational logic**. The `*` creates an implicit sensitivity list that automatically includes every signal read inside the block. This guarantees the block re-evaluates whenever any input changes, preventing the accidental missing-signal bugs that plagued manually written sensitivity lists in older Verilog. SystemVerilog prefers `always_comb` as it also enforces that no latches are inferred.

### Q3: What is the purpose of a module?
**Answer:** A **module** is the fundamental building block of Verilog/SystemVerilog hardware description. It encapsulates a piece of design with a well-defined interface (port list) and an internal implementation (wire declarations, always blocks, instantiations). Modules support hierarchical design by allowing one module to instantiate others, enabling a design to be decomposed into manageable, reusable units. Each module boundary corresponds to a potential synthesis or simulation boundary.

---

## Coding Tasks

### Task 1
Write a Verilog module for a 4-bit AND gate.

```systemverilog
module and4bit (
    input  logic [3:0] a,
    input  logic [3:0] b,
    output logic [3:0] y
);
  assign y = a & b;
endmodule
```

### Task 2
Add a testbench to toggle the inputs of `and4bit`.

```systemverilog
module tb_and4bit;
  logic [3:0] a, b, y;

  // Instantiate DUT
  and4bit dut (
    .a(a),
    .b(b),
    .y(y)
  );

  initial begin
    $display("time  a     b     y");
    a = 4'b0000; b = 4'b0000; #10;
    $display("%0t   %b  %b  %b", $time, a, b, y);

    a = 4'b1010; b = 4'b1100; #10;
    $display("%0t  %b  %b  %b", $time, a, b, y);

    a = 4'b1111; b = 4'b1111; #10;
    $display("%0t  %b  %b  %b", $time, a, b, y);

    a = 4'b0101; b = 4'b1010; #10;
    $display("%0t  %b  %b  %b", $time, a, b, y);

    $finish;
  end
endmodule
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
always (posedge clk)
  a = b;
```

**Bug:** The `always` keyword is missing the `@` event-control operator. Without `@(posedge clk)` the simulator does not know what event to trigger on, causing a syntax error.

**Fixed code:**
```systemverilog
always @(posedge clk)
  a <= b;   // also changed to non-blocking for proper FF modelling
```

**Explanation:** `always` requires an event-control expression written as `@(<sensitivity-list>)` to specify when the block should execute. `@(posedge clk)` tells the simulator to trigger on the rising edge of `clk`. The assignment was also changed from blocking (`=`) to non-blocking (`<=`) because flip-flop behaviour must be modelled with non-blocking assignments to avoid race conditions in simulation.
