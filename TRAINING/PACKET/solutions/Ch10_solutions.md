# Chapter 10 — UVM Phases : Solutions

## Conceptual Questions

### Q1: What happens in the build phase?
**Answer:** The **build phase** (`build_phase`) is a top-down function phase where components create and configure their child components using `type_id::create()`. It executes from the top of the hierarchy (test) downward (env → agent → driver/monitor), so parent components build children before children build their own children. Config DB gets and factory overrides should also be applied here. By the end of build_phase, the entire component hierarchy is instantiated.

### Q2: What is the purpose of the connect phase?
**Answer:** The **connect phase** (`connect_phase`) is a bottom-up function phase where TLM ports are connected to their corresponding exports and implementations. This is where `analysis_port.connect(analysis_export)` calls are made, and where a driver's `seq_item_port` is connected to the sequencer's `seq_item_export`. Connect runs bottom-up so that child ports exist before parents attempt to connect them.

### Q3: Why do we use objections in the run phase?
**Answer:** The `run_phase` is a time-consuming (task) phase that runs simultaneously across all components. UVM uses the **objection mechanism** to determine when simulation should end — the phase ends only when all raised objections have been dropped. Without objections, the scheduler would not know when all stimulus is complete and would either end prematurely or never end. A component raises an objection before starting work and drops it when done; when the count reaches zero UVM orderly shuts down the run phase.

---

## Coding Tasks

### Task 1
Write a component that prints a message in build_phase, connect_phase, and run_phase.

```systemverilog
class phase_demo_comp extends uvm_component;
  `uvm_component_utils(phase_demo_comp)

  function new(string name = "phase_demo_comp", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info(get_name(), ">>> build_phase: creating children <<<", UVM_MEDIUM)
  endfunction

  function void connect_phase(uvm_phase phase);
    `uvm_info(get_name(), ">>> connect_phase: connecting TLM ports <<<", UVM_MEDIUM)
  endfunction

  task run_phase(uvm_phase phase);
    `uvm_info(get_name(), ">>> run_phase: running stimulus <<<", UVM_MEDIUM)
    #50;
    `uvm_info(get_name(), ">>> run_phase: stimulus complete <<<", UVM_MEDIUM)
  endtask
endclass
```

### Task 2
Raise and drop objections in run_phase.

```systemverilog
task run_phase(uvm_phase phase);
  phase.raise_objection(this, "Starting stimulus");
  `uvm_info(get_name(), "Objection raised — starting work", UVM_MEDIUM)

  // Perform stimulus
  #100;

  `uvm_info(get_name(), "Work done — dropping objection", UVM_MEDIUM)
  phase.drop_objection(this, "Stimulus complete");
endtask
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
task run_phase();
  phase.raise_objection;
  #10;
  phase.drop_objection;
endtask
```

**Bug:** Three errors: (1) `run_phase` is missing its required argument `uvm_phase phase`. (2) `raise_objection` requires at least one argument — the calling object (`this`) — so the scheduler can track which component raised it. (3) Same issue for `drop_objection`.

**Fixed code:**
```systemverilog
task run_phase(uvm_phase phase);          // Fixed: added uvm_phase phase arg
  phase.raise_objection(this);           // Fixed: added (this) argument
  #10;
  phase.drop_objection(this);            // Fixed: added (this) argument
endtask
```

**Explanation:** The `uvm_phase phase` argument is injected by the UVM scheduler when it calls the phase method — it is the handle through which the component interacts with the phase controller. `raise_objection(this)` passes the calling component as the objection owner, allowing UVM to generate a useful debug message naming which component is holding the phase active. Omitting `this` causes a compilation error because `raise_objection` has a mandatory `uvm_object` argument.
