# Chapter 03 — SystemVerilog Data Types : Solutions

## Conceptual Questions

### Q1: What is the difference between packed and unpacked arrays?
**Answer:** A **packed array** stores all bits contiguously in memory as a single vector — the dimensions are declared to the left of the variable name (e.g., `bit [3:0][7:0] data` is a 32-bit vector). You can perform bitwise and arithmetic operations on the whole packed array as if it were a single word. An **unpacked array** stores elements individually in memory with the dimensions declared to the right of the variable name (e.g., `bit data [3:0]`). You cannot treat an unpacked array as a single vector; you must access individual elements.

### Q2: When should you use a queue?
**Answer:** Use a **queue** (`[$]`) when you need a dynamically sized, ordered collection where elements are frequently added or removed at either end — like a FIFO or task scheduling structure. Queues support `push_front`, `push_back`, `pop_front`, and `pop_back` methods. They are preferred over dynamic arrays when the size changes often because resizing a dynamic array requires explicit reallocation, whereas queues grow and shrink automatically with O(1) end operations.

### Q3: What is the difference between bit and logic?
**Answer:** `bit` is a 2-state data type (values 0 and 1 only) that initialises to 0. `logic` is a 4-state data type (values 0, 1, X — unknown, and Z — high-impedance) that initialises to X. Use `bit` in verification environments (testbenches, classes) for efficiency when X/Z propagation is not needed. Use `logic` in RTL and interface declarations where X and Z have physical significance and must be correctly propagated during simulation.

---

## Coding Tasks

### Task 1
Declare a packed array of 16 bytes, a dynamic array of ints, and a queue of bytes.

```systemverilog
// Packed array: 16 bytes stored as a contiguous 128-bit vector
bit [15:0][7:0] packed_bytes;

// Dynamic array of ints (size determined at runtime)
int dyn_arr[];

// Queue of bytes (unlimited depth, FIFO-friendly)
byte bq[$];
```

### Task 2
Push 10 values into the queue.

```systemverilog
module ch03_task2;
  byte bq[$];

  initial begin
    for (int i = 0; i < 10; i++) begin
      bq.push_back(byte'(i * 10));
      $display("Pushed %0d  | queue size = %0d", i * 10, bq.size());
    end
    $display("Final queue contents:");
    foreach (bq[i])
      $display("  bq[%0d] = %0d", i, bq[i]);
  end
endmodule
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
int q[];
q.push_back(5);
```

**Bug:** `int q[]` declares a **dynamic array**, not a queue. Dynamic arrays do not have `push_back()` (or any push/pop methods). The `push_back` method belongs exclusively to queues, which are declared with `[$]`.

**Fixed code:**
```systemverilog
int q[$];        // Fixed: changed [] to [$] to declare a queue
q.push_back(5); // Now valid — queues support push_back
```

**Explanation:** In SystemVerilog, `[]` after a type creates a dynamic array (size must be set with `new[N]` before use) while `[$]` creates an unbounded queue. Only queue types have the `push_back`, `push_front`, `pop_back`, and `pop_front` built-in methods. Changing the declaration to `q[$]` makes the code compile and run correctly.
