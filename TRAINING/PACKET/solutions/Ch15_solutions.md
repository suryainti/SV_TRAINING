# Chapter 15 — UVM Environment & Scoreboard : Solutions

## Conceptual Questions

### Q1: What is the purpose of the environment?
**Answer:** The **environment** (`uvm_env`) is the top-level container for all verification IP components — agents, scoreboards, coverage collectors, virtual sequencers, and checkers. It is responsible for instantiating all these components in `build_phase` and connecting their TLM ports in `connect_phase`. The environment represents one complete, self-contained verification block for a specific DUT or subsystem, making it the unit of reuse across different tests and projects.

### Q2: How does the scoreboard receive transactions?
**Answer:** The scoreboard implements a `uvm_analysis_imp` (analysis export/implementation) which provides a `write()` method. The monitor's `uvm_analysis_port` is connected to this export in the environment's `connect_phase` via `mon.ap.connect(sb.analysis_export)`. After connection, every `ap.write(pkt)` call in the monitor automatically invokes `sb.write(pkt)`, delivering the observed transaction to the scoreboard without any polling or polling loops.

### Q3: Why is the environment the top-level container for agents?
**Answer:** The environment sits between the test (which controls what stimulus runs) and the agents (which interact with specific interfaces). By encapsulating agents within the environment, the test only needs to know about the environment's public interface (configuration objects, virtual sequencers), not the internal structure of each agent. This abstraction layer enables the same environment to be instantiated multiple times in a system-level testbench, and tests to focus on high-level scenarios rather than agent connectivity details.

---

## Coding Tasks

### Task 1
Create an environment that instantiates an agent, scoreboard, and connects monitor→scoreboard.

```systemverilog
class my_env extends uvm_env;
  `uvm_component_utils(my_env)

  my_agent      agt;
  my_scoreboard sb;

  function new(string name = "my_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agt = my_agent::type_id::create("agt", this);
    sb  = my_scoreboard::type_id::create("sb",  this);
  endfunction

  function void connect_phase(uvm_phase phase);
    // Connect monitor analysis port to scoreboard analysis export
    agt.mon.ap.connect(sb.analysis_export);
  endfunction
endclass
```

### Task 2
Write a scoreboard that stores expected packets, compares actual packets, and prints mismatches.

```systemverilog
class my_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(my_scoreboard)

  uvm_analysis_imp #(my_item, my_scoreboard) analysis_export;

  my_item exp_queue[$];   // queue of expected packets
  int     pass_count;
  int     fail_count;

  function new(string name = "my_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
  endfunction

  // Called by monitor via analysis port
  function void write(my_item observed);
    my_item expected;
    if (exp_queue.size() == 0) begin
      `uvm_warning("SB", "No expected packet — cannot compare")
      return;
    end
    expected = exp_queue.pop_front();
    if (observed.addr === expected.addr && observed.data === expected.data) begin
      `uvm_info("SB", "PASS: observed matches expected", UVM_MEDIUM)
      pass_count++;
    end else begin
      `uvm_error("SB", $sformatf(
        "MISMATCH! expected addr=0x%0h data=0x%0h, got addr=0x%0h data=0x%0h",
        expected.addr, expected.data, observed.addr, observed.data))
      fail_count++;
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB", $sformatf("Results — PASS: %0d  FAIL: %0d",
              pass_count, fail_count), UVM_MEDIUM)
  endfunction
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
mon.ap.connect(sb.exp);
```

**Bug:** The scoreboard's analysis export is not named `exp`. In UVM, `uvm_scoreboard` extends `uvm_component` which does not automatically create an analysis export — you declare it yourself, typically as `analysis_export`. The field name `exp` does not exist.

**Fixed code:**
```systemverilog
mon.ap.connect(sb.analysis_export);   // Fixed: correct export name
```

**Explanation:** The `uvm_analysis_imp` declared in the scoreboard as `analysis_export` is the correct port name. `ap.connect()` requires a `uvm_analysis_export` or `uvm_analysis_imp` argument — connecting to a non-existent field `sb.exp` causes a null-pointer dereference or compilation error. By convention the field is named `analysis_export` (following UVM style) but any valid SystemVerilog identifier could be used as long as it matches the declaration.
