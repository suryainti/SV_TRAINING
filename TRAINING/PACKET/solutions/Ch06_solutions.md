# Chapter 06 — Advanced Randomization : Solutions

## Conceptual Questions

### Q1: What is the difference between rand and randc?
**Answer:** `rand` generates values using a pseudo-random uniform distribution, and the same value can appear on consecutive randomizations. `randc` generates a random cyclic permutation — every value in the variable's domain is generated exactly once before any value repeats, like shuffling and dealing a deck of cards. `randc` guarantees exhaustive coverage in N calls (where N is the number of distinct values) and is useful for ensuring all states are visited without repetition.

### Q2: What is a distribution constraint?
**Answer:** A **distribution constraint** uses the `dist` keyword to assign weighted probabilities to values or ranges. The operator `:=` assigns equal weight to every value in a range individually (so `[1:3] := 10` gives each of 1, 2, and 3 a weight of 10). The operator `:/` distributes total weight across the range (so `[1:3] :/ 10` gives the whole range a combined weight of 10, meaning each value gets ~3.3). Distribution constraints allow you to skew stimulus toward interesting corner cases (e.g., 80% short packets, 20% long packets).

### Q3: When should you use implication constraints?
**Answer:** Use **implication constraints** (`A -> B` or `if (A) B`) when the legal value of one variable depends on the value of another variable. For example, "if the packet type is write, then the data field must be non-zero." Implications are one-directional — the constraint only activates when the antecedent (`A`) is true. They are preferred over equivalent `if`-`else` constructs for clarity and solver efficiency, and they correctly model protocol-specific dependencies between fields.

---

## Coding Tasks

### Task 1
Create a class with `rand bit[7:0] addr` and `rand bit[7:0] len` with a `dist` constraint on `addr`.

```systemverilog
class adv_pkt;
  rand bit [7:0] addr;
  rand bit [7:0] len;

  // dist constraint: addr == 0 gets 20% weight, addr in [1:10] gets 80%
  constraint c_addr_dist {
    addr dist { 0 := 20, [1:10] := 80 };
  }
endclass
```

### Task 2
Add an implication constraint: if `len > 10`, then `addr < 5`.

```systemverilog
class adv_pkt_imp;
  rand bit [7:0] addr;
  rand bit [7:0] len;

  constraint c_addr_dist {
    addr dist { 0 := 20, [1:10] := 80 };
  }

  // Implication: long packets use low addresses
  constraint c_implication {
    (len > 10) -> (addr < 5);
  }
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
constraint c1 { addr dist {0 = 50, 1 = 50}; }
```

**Bug:** The `dist` operator requires `:=` (assign weight to each value individually) or `:/` (distribute total weight across range). The plain `=` operator is not valid syntax inside a `dist` expression.

**Fixed code:**
```systemverilog
constraint c1 { addr dist { 0 := 50, 1 := 50 }; }
```

**Explanation:** In a `dist` set, each element must be followed by `:=` (per-item weight) or `:/` (total weight distributed). Using `:= 50` for both 0 and 1 gives each value equal weight, resulting in approximately 50% probability for each. Plain `=` has no meaning in this context and causes a compilation error.
