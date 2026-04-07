// Chapter 04 — SystemVerilog OOP : Exercise Solutions

// ============================================================
// Task 1 — Base class packet_base
// ============================================================
class packet_base;
  rand bit [7:0] addr;

  function void display();
    $display("[packet_base] addr = 0x%0h", addr);
  endfunction
endclass

// ============================================================
// Task 2 — Derived class packet_ext
// ============================================================
class packet_ext extends packet_base;
  rand bit [7:0] crc;

  // Override display to also print CRC
  function void display();
    super.display();
    $display("[packet_ext]  crc  = 0x%0h", crc);
  endfunction
endclass

// ============================================================
// Debug Challenge — Fixed class hierarchy (endclass added for A)
// ============================================================
class A;
  int x;
endclass        // Fixed: was missing this endclass

class B extends A;
  int y;
endclass

// ============================================================
// Top-level program to exercise all tasks
// ============================================================
program automatic ch04_top;
  packet_base  pb;
  packet_ext   pe;
  packet_base  pb_poly;   // polymorphic handle

  initial begin
    // Task 1
    pb = new();
    void'(pb.randomize());
    $display("=== Task 1: packet_base ===");
    pb.display();

    // Task 2
    pe = new();
    void'(pe.randomize());
    $display("\n=== Task 2: packet_ext ===");
    pe.display();

    // Polymorphism demo
    pb_poly = pe;   // base handle pointing to derived object
    $display("\n=== Polymorphism (virtual dispatch) ===");
    pb_poly.display();   // calls packet_ext::display if display is virtual

    // Debug fix demo
    begin
      B b_obj = new();
      b_obj.x = 10;
      b_obj.y = 20;
      $display("\n=== Debug Fix: A/B hierarchy ===");
      $display("  b_obj.x = %0d, b_obj.y = %0d", b_obj.x, b_obj.y);
    end
  end
endprogram
