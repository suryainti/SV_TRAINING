# Chapter 04 — SystemVerilog OOP : Solutions

## Conceptual Questions

### Q1: What is inheritance?
**Answer:** Inheritance allows a **child class** (subclass) to automatically acquire all the properties (variables) and methods (functions/tasks) of a **parent class** (superclass), using the `extends` keyword. The child can then add new members or override existing ones. This promotes code reuse — common functionality is written once in the base class and specialised in derived classes without duplication.

### Q2: What is polymorphism?
**Answer:** Polymorphism allows a base-class handle to refer to an object of a derived class and to call overridden methods that execute the derived class's version at runtime. In SystemVerilog this is achieved with the `virtual` keyword on methods — declaring a method `virtual` in the base class means any derived class override is dynamically dispatched. This enables generic code (e.g., a list of `packet_base` handles) to process objects of many types correctly without type-specific branching.

### Q3: Why are classes useful in verification?
**Answer:** Classes provide **encapsulation** (data and behaviour bundled together), **reusability** (base classes extended for different protocols), **randomization** (class variables can be declared `rand`), and **dynamic allocation** (objects created with `new()` as needed). The UVM library is entirely built on classes. Without OOP, verification environments would be monolithic, hard to maintain, and impossible to reuse across projects.

---

## Coding Tasks

### Task 1
Create base class `packet_base` with `rand bit[7:0] addr` and a `display()` function.

```systemverilog
class packet_base;
  rand bit [7:0] addr;

  function void display();
    $display("[packet_base] addr = 0x%0h", addr);
  endfunction
endclass
```

### Task 2
Extend `packet_base` into `packet_ext` adding `rand bit[7:0] crc`.

```systemverilog
class packet_ext extends packet_base;
  rand bit [7:0] crc;

  // Override display to include CRC
  function void display();
    super.display();
    $display("[packet_ext] crc  = 0x%0h", crc);
  endfunction
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
class A;
  int x;
class B extends A;
  int y;
endclass
```

**Bug:** Class `A` is never closed with `endclass`. The parser sees `class B` starting before `class A` is finished, which is illegal — class definitions cannot be nested in SystemVerilog (unlike some other OOP languages).

**Fixed code:**
```systemverilog
class A;
  int x;
endclass       // Fixed: added missing endclass for A

class B extends A;
  int y;
endclass
```

**Explanation:** Every `class` declaration in SystemVerilog must be terminated with a matching `endclass`. Without it the compiler tries to parse `class B extends A;` as a member of class A, producing a syntax error. Adding `endclass` after `int x;` properly closes class A before class B begins.
