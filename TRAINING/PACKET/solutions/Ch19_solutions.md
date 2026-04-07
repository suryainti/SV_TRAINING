# Chapter 19 — UVM Reporting & Objections : Solutions

## Conceptual Questions

### Q1: What is the purpose of UVM reporting macros?
**Answer:** UVM reporting macros (`` `uvm_info ``, `` `uvm_warning ``, `` `uvm_error ``, `` `uvm_fatal ``) provide a standardised, filterable message system. Each message has a verbosity level (UVM_NONE, UVM_LOW, UVM_MEDIUM, UVM_HIGH, UVM_FULL) and a message ID string, allowing fine-grained control of which messages appear during simulation. The infrastructure automatically prepends the component's hierarchical name, simulation time, and severity — making logs self-documenting. `` `uvm_error `` increments an error counter; `` `uvm_fatal `` immediately terminates simulation. The verbosity threshold can be adjusted per-component without recompilation.

### Q2: Why do we use objections in run_phase?
**Answer:** The `run_phase` executes in all components simultaneously as parallel threads. UVM uses the **objection mechanism** as a distributed vote on when the phase should end — the phase only ends when every raised objection has been dropped. Without objections, the scheduler cannot distinguish between a component that has genuinely finished its work and one that never started. Using `raise_objection(this)` at the start and `drop_objection(this)` at the end allows each component to independently signal its completion while the phase continues as long as any component holds an objection.

### Q3: What happens if objections are not dropped?
**Answer:** If a component raises an objection and never drops it, the `run_phase` never ends and the simulation **hangs indefinitely** (or until a simulator timeout is reached). This is a common debugging scenario — simulation runs forever because a `drop_objection` was either missing, placed after a fatal error that bypassed it, or inside a conditional branch that was never taken. UVM provides the `+UVM_OBJECTION_TRACE` plusarg to print objection raise/drop events, making it easier to identify which component is holding the phase open.

---

## Coding Tasks

### Task 1
Write a component that prints `uvm_info`, `uvm_warning`, and `uvm_error`.

```systemverilog
class report_demo extends uvm_component;
  `uvm_component_utils(report_demo)

  function new(string name = "report_demo", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);

    `uvm_info("DEMO",    "This is an informational message",   UVM_MEDIUM)
    `uvm_warning("DEMO", "This is a warning — check this!")
    `uvm_error("DEMO",   "This is a non-fatal error — simulation continues")

    // uvm_fatal would stop here — included as comment only:
    // `uvm_fatal("DEMO", "This is fatal — simulation stops immediately")

    phase.drop_objection(this);
  endtask
endclass
```

### Task 2
Raise an objection, wait 20 cycles (with a 10-ns clock = 200 ns), then drop it.

```systemverilog
task run_phase(uvm_phase phase);
  phase.raise_objection(this, "Waiting 20 cycles");
  `uvm_info(get_name(), "Objection raised — waiting 20 clock cycles", UVM_MEDIUM)

  repeat (20) @(posedge clk);   // wait 20 clock edges

  `uvm_info(get_name(), "20 cycles elapsed — dropping objection", UVM_MEDIUM)
  phase.drop_objection(this, "20 cycles done");
endtask
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
phase.raise_objection;
#10;
phase.drop_objection;
```

**Bug:** Both `raise_objection` and `drop_objection` require at least one argument — the objection owner (`this`). Without the argument, the compiler rejects the call because the mandatory `uvm_object` parameter is missing. Additionally, in a component's `run_phase` the phase handle must be the `uvm_phase phase` argument received by the task.

**Fixed code:**
```systemverilog
phase.raise_objection(this);   // Fixed: added (this) argument
#10;
phase.drop_objection(this);    // Fixed: added (this) argument
```

**Explanation:** The `uvm_phase::raise_objection(uvm_object obj, string description = "")` signature requires at minimum the `obj` argument so UVM's objection tracker knows which component is responsible for keeping the phase alive. Passing `this` identifies the calling component. Without it, the call is syntactically invalid. The optional `description` string is useful for objection tracing (`+UVM_OBJECTION_TRACE`) to see meaningful messages when debugging hangs.
