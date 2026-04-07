// Chapter 06 — Advanced Randomization : Exercise Solutions

// ============================================================
// Task 1 — Class with dist constraint on addr
// ============================================================
class adv_pkt;
  rand bit [7:0] addr;
  rand bit [7:0] len;

  // addr == 0 given weight 20, addr in [1:10] given weight 80 per value
  constraint c_addr_dist {
    addr dist { 0 := 20, [1:10] := 80 };
  }
endclass

// ============================================================
// Task 2 — Add implication constraint
// ============================================================
class adv_pkt_imp;
  rand bit [7:0] addr;
  rand bit [7:0] len;

  constraint c_addr_dist {
    addr dist { 0 := 20, [1:10] := 80 };
  }

  // If len > 10 then addr must be < 5
  constraint c_implication {
    (len > 10) -> (addr < 5);
  }
endclass

// ============================================================
// Debug Challenge — Fixed dist syntax (:= instead of =)
// ============================================================
class debug_dist_pkt;
  rand bit [7:0] addr;

  // Fixed: was "addr dist {0 = 50, 1 = 50}" — corrected to :=
  constraint c1 { addr dist { 0 := 50, 1 := 50 }; }
endclass

// ============================================================
// Top-level program
// ============================================================
program automatic ch06_top;
  adv_pkt       p1;
  adv_pkt_imp   p2;
  debug_dist_pkt dp;

  initial begin
    // Task 1
    p1 = new();
    $display("=== Task 1: dist constraint ===");
    repeat (8) begin
      assert(p1.randomize()) else $fatal(1, "rand failed");
      $display("  addr = %0d  len = %0d", p1.addr, p1.len);
    end

    // Task 2
    p2 = new();
    $display("\n=== Task 2: implication constraint ===");
    repeat (8) begin
      assert(p2.randomize()) else $fatal(1, "rand failed");
      $display("  addr = %0d  len = %0d", p2.addr, p2.len);
      if (p2.len > 10)
        $display("    -> len>10, addr must be <5: %s",
                 (p2.addr < 5) ? "PASS" : "FAIL");
    end

    // Debug fix
    dp = new();
    $display("\n=== Debug Fix: dist := ===");
    repeat (6) begin
      assert(dp.randomize()) else $fatal(1, "rand failed");
      $display("  addr = %0d", dp.addr);
    end
  end
endprogram
