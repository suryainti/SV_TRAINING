# Chapter 01 — Introduction to SystemVerilog : Solutions

## Conceptual Questions

### Q1: What are the three pillars of SystemVerilog?
**Answer:** The three pillars of SystemVerilog are: (1) **Design** — hardware description using enhanced RTL constructs beyond Verilog; (2) **Verification** — object-oriented, constrained-random, and assertion-based verification capabilities; and (3) **Assertions** — both immediate and concurrent assertion mechanisms (SVA) that allow formal specification of design intent. Together these make SystemVerilog a unified language for the full design-and-verification flow.

### Q2: Why is SystemVerilog preferred over Verilog for verification?
**Answer:** SystemVerilog provides object-oriented programming (classes, inheritance, polymorphism), constrained-random stimulus generation (`rand`/`randc` with constraint blocks), functional coverage (`covergroup`/`coverpoint`), and a rich set of verification-specific data types (dynamic arrays, queues, associative arrays). Verilog lacks all of these, making it impossible to build scalable, reusable testbenches. SystemVerilog also supports the UVM methodology library which is the industry standard for structured verification.

### Q3: Explain the difference between design constructs and verification constructs.
**Answer:** Design constructs describe synthesizable hardware behaviour — modules, always blocks, assign statements, flip-flops, and gates. These constructs can be mapped to physical logic by a synthesis tool. Verification constructs are simulation-only — classes, randomization, coverage groups, clocking blocks, program blocks, and the UVM library. They exist solely to generate and check stimulus; they have no hardware equivalent and cannot be synthesized. Mixing the two incorrectly (e.g., using a class in RTL) will cause synthesis errors.

---

## Coding Tasks

### Task 1
Create a simple SystemVerilog class with two random variables (`addr` and `data`).

```systemverilog
class simple_pkt;
  rand bit [7:0] addr;
  rand bit [7:0] data;
endclass
```

### Task 2
Add a `display()` function inside the class to print both values.

```systemverilog
class simple_pkt;
  rand bit [7:0] addr;
  rand bit [7:0] data;

  function void display();
    $display("[simple_pkt] addr = 0x%0h  data = 0x%0h", addr, data);
  endfunction
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
class pkt;
  rand bit[7:0] addr
  rand bit[7:0] data;
endclass
```

**Bug:** Missing semicolon at the end of the `rand bit[7:0] addr` declaration. In SystemVerilog every statement and declaration must be terminated with a semicolon; omitting it is a syntax error.

**Fixed code:**
```systemverilog
class pkt;
  rand bit [7:0] addr;   // <-- semicolon added
  rand bit [7:0] data;
endclass
```

**Explanation:** SystemVerilog (like C/C++) requires a semicolon to terminate every declaration. The parser sees `rand bit[7:0] addr rand` as a malformed declaration and fails. Adding `;` after `addr` allows the parser to correctly separate the two variable declarations.
