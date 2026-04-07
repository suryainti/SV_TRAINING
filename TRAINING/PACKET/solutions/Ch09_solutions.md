# Chapter 09 — UVM Basics : Solutions

## Conceptual Questions

### Q1: What is the purpose of the UVM factory?
**Answer:** The UVM factory is a registry-based object creation mechanism that decouples object construction from the code that requests objects. Instead of calling `new()` directly, components call `type_id::create()`, which asks the factory for the object. This allows a test to **override** any class with a derived class at runtime (type override or instance override) without modifying any existing code. The factory enables testbench configurability and reuse across projects.

### Q2: What is a sequence item?
**Answer:** A **sequence item** (extending `uvm_sequence_item`) is the atomic transaction that a sequence sends to the driver. It encapsulates all the fields of one bus transaction (address, data, command, etc.) along with randomization constraints. The driver receives sequence items from the sequencer, unpacks the fields, and drives the physical signals on the interface. Sequence items are factory-registered so they can be overridden for protocol variations.

### Q3: What is the difference between a driver and a monitor?
**Answer:** A **driver** is an **active** component that receives sequence items from the sequencer and drives physical signal values onto the DUT interface — it converts abstract transactions into pin-level activity. A **monitor** is a **passive** component that samples the DUT interface signals, reconstructs abstract transactions from the observed waveforms, and broadcasts them via analysis ports to scoreboards and coverage collectors. The driver writes to the interface; the monitor only reads it.

---

## Coding Tasks

### Task 1
Create a simple sequence item with `rand bit[7:0] addr` and `rand bit[7:0] data`.

```systemverilog
class my_seq_item extends uvm_sequence_item;
  `uvm_object_utils(my_seq_item)

  rand bit [7:0] addr;
  rand bit [7:0] data;

  function new(string name = "my_seq_item");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("addr=0x%0h data=0x%0h", addr, data);
  endfunction
endclass
```

### Task 2
Register it with the factory.

The registration is performed by the `` `uvm_object_utils(my_seq_item) `` macro shown in Task 1. This macro:
1. Registers `my_seq_item` with the UVM factory under its class name.
2. Implements `get_type_name()` and `create()` virtual methods required by the factory.
3. Enables type and instance overrides using `my_seq_item::type_id::create()`.

```systemverilog
// Usage — factory-aware creation:
my_seq_item item;
item = my_seq_item::type_id::create("item");
assert(item.randomize());
$display("Created: %s", item.convert2string());
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
class my_item extends uvm_sequence_item;
  rand bit[7:0] a;
  uvm_object_utils
endclass
```

**Bug:** Two errors: (1) `uvm_object_utils` must be a macro invocation with a backtick (`` ` ``) prefix and must take the class name as an argument in parentheses. (2) The class is missing a `new()` constructor, which is required for UVM objects.

**Fixed code:**
```systemverilog
class my_item extends uvm_sequence_item;
  `uvm_object_utils(my_item)   // Fixed: added backtick and class name argument

  rand bit [7:0] a;

  function new(string name = "my_item");   // Fixed: added constructor
    super.new(name);
  endfunction
endclass
```

**Explanation:** UVM registration macros are compiler directives that start with a backtick (`` ` ``). Without the backtick, the tool sees `uvm_object_utils` as an undefined identifier. The parentheses with the class name are mandatory — the macro uses the name to generate the factory registration code. The `new()` constructor is required by all UVM objects to properly initialise the base class with `super.new(name)`.
