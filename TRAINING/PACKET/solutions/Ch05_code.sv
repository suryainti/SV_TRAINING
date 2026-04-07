// Chapter 05 — Randomization Basics : Exercise Solutions

// ============================================================
// Task 1 — Class with rand len and range constraint
// ============================================================
class length_pkt;
  rand bit [7:0] len;

  constraint c_len {
    len inside {[1:32]};
  }
endclass

// ============================================================
// Debug Challenge — Fixed constraint syntax
// ============================================================
class debug_pkt;
  rand bit [7:0] len;

  // Fixed: was "len = [1:10]" — corrected to use inside operator
  constraint c1 { len inside {[1:10]}; }
endclass

// ============================================================
// Task 2 — Randomize 10 times and print
// ============================================================
program automatic ch05_top;
  length_pkt pkt;
  debug_pkt  dpkt;

  initial begin
    // Task 2
    pkt = new();
    $display("=== Task 2: Randomizing length_pkt 10 times ===");
    repeat (10) begin
      assert(pkt.randomize())
        else $fatal(1, "Randomization failed!");
      $display("  len = %0d (0x%0h)", pkt.len, pkt.len);
    end

    // Debug fix verification
    dpkt = new();
    $display("\n=== Debug Fix: constraint inside ===");
    repeat (5) begin
      assert(dpkt.randomize())
        else $fatal(1, "Randomization failed!");
      $display("  len = %0d", dpkt.len);
    end
  end
endprogram
