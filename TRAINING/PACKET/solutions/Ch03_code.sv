// Chapter 03 — SystemVerilog Data Types : Exercise Solutions

// ============================================================
// Task 1 — Packed array, dynamic array, queue declarations
// Task 2 — Push 10 values into the queue
// Debug  — Fixed queue declaration
// ============================================================
program automatic ch03_top;

  // Task 1 declarations
  bit [15:0][7:0] packed_bytes;   // packed array of 16 bytes (128-bit vector)
  int             dyn_arr[];      // dynamic array of ints
  byte            bq[$];          // queue of bytes

  // Debug Challenge fix: correct queue declaration
  int q[$];   // Fixed: was "int q[]" (dynamic array) — changed to q[$] (queue)

  initial begin
    // ---- Task 1: show packed array ----
    $display("=== Task 1: Packed Array ===");
    for (int i = 0; i < 16; i++)
      packed_bytes[i] = byte'(i + 1);
    for (int i = 0; i < 16; i++)
      $display("  packed_bytes[%0d] = 0x%0h", i, packed_bytes[i]);

    // ---- Task 1: dynamic array ----
    $display("\n=== Task 1: Dynamic Array ===");
    dyn_arr = new[5];
    foreach (dyn_arr[i]) dyn_arr[i] = i * 3;
    foreach (dyn_arr[i]) $display("  dyn_arr[%0d] = %0d", i, dyn_arr[i]);

    // ---- Task 2: push 10 values into queue ----
    $display("\n=== Task 2: Queue push_back ===");
    for (int i = 0; i < 10; i++) begin
      bq.push_back(byte'(i * 10));
      $display("  Pushed %0d  | queue size = %0d", i * 10, bq.size());
    end
    $display("Final queue:");
    foreach (bq[i])
      $display("  bq[%0d] = %0d", i, bq[i]);

    // ---- Debug Challenge: fixed push_back on proper queue ----
    $display("\n=== Debug Fix: int queue ===");
    q.push_back(5);
    q.push_back(10);
    $display("  q[0] = %0d, q[1] = %0d", q[0], q[1]);
  end

endprogram
