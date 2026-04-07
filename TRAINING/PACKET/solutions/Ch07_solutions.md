# Chapter 07 — SystemVerilog Interfaces : Solutions

## Conceptual Questions

### Q1: Why are interfaces used in verification?
**Answer:** Interfaces provide a **single, reusable bundle** of signals that can be passed to both the DUT and the testbench as a single handle. They eliminate the need to pass every individual signal as a port, making the testbench portable when the protocol changes — you update the interface definition in one place rather than every module that uses those signals. They also support clocking blocks (for precise timing control) and modports (for role-specific access restrictions), which are essential for building clean driver/monitor code.

### Q2: What is a modport?
**Answer:** A **modport** defines a directional view of an interface for a specific component. It specifies which signals are `input`, `output`, or `inout` from the perspective of the connected module. For example, a driver modport might declare `output valid, data` and `input ready`, while a monitor modport might declare everything as `input`. Modports enforce correct connectivity at compile time and communicate design intent clearly, preventing a driver from accidentally reading a signal it should only drive.

### Q3: How do interfaces reduce port clutter?
**Answer:** Without interfaces, every signal must appear as an individual port in every module that uses it — a 32-signal AXI bus would require 32 entries in every module port list and every instantiation. With an interface, you declare all signals once in the interface definition and then pass a **single interface handle** to each module. This dramatically reduces port list size, eliminates copy-paste errors, simplifies module instantiation, and makes protocol changes easy (adding a signal to the interface propagates automatically to all users).

---

## Coding Tasks

### Task 1
Create interface `bus_if` with `logic valid`, `logic [7:0] data`, and `logic ready`.

```systemverilog
interface bus_if (input logic clk);
  logic        valid;
  logic [7:0]  data;
  logic        ready;
endinterface
```

### Task 2
Add two modports: `drv_mp` (output valid, data; input ready) and `mon_mp` (input all signals).

```systemverilog
interface bus_if (input logic clk);
  logic        valid;
  logic [7:0]  data;
  logic        ready;

  // Driver perspective: drives valid and data, samples ready
  modport drv_mp (
    output valid,
    output data,
    input  ready,
    input  clk
  );

  // Monitor perspective: passively observes all signals
  modport mon_mp (
    input valid,
    input data,
    input ready,
    input clk
  );
endinterface
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
interface intf(clk);
  logic a;
  modport mp (input a, clk);
endinterface
```

**Bug:** The interface port `clk` is declared without a type. Interface ports must have explicit direction and type declarations, just like module ports. `clk` should be declared as `input logic clk`.

**Fixed code:**
```systemverilog
interface intf (input logic clk);  // Fixed: added "input logic" to clk port
  logic a;
  modport mp (input a, input clk);
endinterface
```

**Explanation:** Interface port lists follow the same rules as module port lists — each port must have a direction (`input`, `output`, `inout`) and a data type (`logic`, `wire`, etc.). Writing `(clk)` without a direction/type is ambiguous and will cause a compilation error. Adding `input logic` gives the compiler the information it needs to correctly connect the clock signal from an external source.
