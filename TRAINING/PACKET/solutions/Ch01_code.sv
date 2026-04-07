// Chapter 01 — Introduction to SystemVerilog : Exercise Solutions
// Demonstrates basic class declaration, rand variables, display function,
// and the corrected debug challenge.

// ============================================================
// Task 1 & Task 2 — Class with rand variables and display()
// ============================================================
class simple_pkt;
  rand bit [7:0] addr;
  rand bit [7:0] data;

  function void display();
    $display("[simple_pkt] addr = 0x%0h  data = 0x%0h", addr, data);
  endfunction
endclass

// ============================================================
// Debug Challenge — Fixed class (missing semicolon corrected)
// ============================================================
class pkt;
  rand bit [7:0] addr;   // Fixed: added missing semicolon
  rand bit [7:0] data;
endclass

// ============================================================
// Top-level program block to exercise the classes
// ============================================================
program automatic ch01_top;
  simple_pkt sp;
  pkt        p;

  initial begin
    sp = new();
    repeat (3) begin
      void'(sp.randomize());
      sp.display();
    end

    p = new();
    void'(p.randomize());
    $display("[pkt] addr = 0x%0h  data = 0x%0h", p.addr, p.data);
  end
endprogram
