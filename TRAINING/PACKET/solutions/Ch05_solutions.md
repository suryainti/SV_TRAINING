# Chapter 05 — Randomization Basics : Solutions

## Conceptual Questions

### Q1: What is the difference between rand and randc?
**Answer:** `rand` generates values using a pseudo-random distribution — the same value can repeat on consecutive calls. `randc` (random cyclic) generates values in a random permutation of all possible values before any value repeats, similar to shuffling a deck of cards. Use `randc` when you need exhaustive coverage of the value space with no repeats within a cycle (e.g., ensuring every possible address is exercised exactly once per sweep).

### Q2: What is a constraint block?
**Answer:** A constraint block (`constraint <name> { ... }`) is a declarative specification of legal values for `rand` and `randc` variables. The solver uses the constraints to restrict the solution space before generating values. Constraints can express ranges (`inside`), distributions (`dist`), relational conditions, implications, and inter-variable dependencies. They are part of the class and are active by default during `randomize()`, but can be disabled selectively with `constraint_mode(0)`.

### Q3: What happens if randomization fails?
**Answer:** If the constraint solver cannot find a legal solution (over-constrained or contradictory constraints), `randomize()` returns `0` (failure) and the variables retain their previous values. In SystemVerilog the return value of `randomize()` should always be checked. If not checked (e.g., `void'(obj.randomize())`), failures are silently ignored, which can lead to repeated or incorrect stimulus. Best practice is to use `assert(obj.randomize())` so the simulation aborts with an error message if randomization fails.

---

## Coding Tasks

### Task 1
Create a class with `rand bit[7:0] len` and constraint `len inside {[1:32]}`.

```systemverilog
class length_pkt;
  rand bit [7:0] len;

  constraint c_len {
    len inside {[1:32]};
  }
endclass
```

### Task 2
Randomize the object 10 times and print the values.

```systemverilog
program automatic ch05_task2;
  length_pkt pkt;

  initial begin
    pkt = new();
    $display("Randomizing length_pkt 10 times:");
    repeat (10) begin
      assert(pkt.randomize())
        else $fatal(1, "Randomization failed!");
      $display("  len = %0d (0x%0h)", pkt.len, pkt.len);
    end
  end
endprogram
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
constraint c1 { len = [1:10]; }
```

**Bug:** Two errors: (1) The range syntax `[1:10]` is used with the assignment operator `=`, which is not valid inside a constraint block. (2) To express membership in a range, the correct syntax is `inside {[1:10]}`.

**Fixed code:**
```systemverilog
constraint c1 { len inside {[1:10]}; }
```

**Explanation:** Inside a constraint block, `=` would be interpreted as a solver equality (which only accepts a single value, not a range). The `inside` operator is the correct SystemVerilog keyword for set/range membership tests. The curly braces `{}` delimit the value set (which can contain individual values and ranges like `[1:10]`). The semicolon inside the constraint body terminates the individual constraint expression.
