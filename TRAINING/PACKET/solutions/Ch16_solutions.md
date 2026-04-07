# Chapter 16 — UVM Test Layer : Solutions

## Conceptual Questions

### Q1: What is the purpose of a UVM test?
**Answer:** The **UVM test** is the top-level, user-visible component that orchestrates a specific verification scenario. It instantiates the environment, applies configuration (via config DB or direct field assignment), selects and starts the appropriate sequences, and controls the overall test flow. Each test class corresponds to one test scenario (smoke test, stress test, error injection test), and the test to run is selected at runtime via `run_test("test_name")` or the `+UVM_TESTNAME` plus-arg — no RTL changes are required to switch scenarios.

### Q2: How does a test configure the environment?
**Answer:** A test configures the environment primarily through the **UVM config DB** (`uvm_config_db::set()`) in `build_phase`, before the environment builds its children. Configuration objects can also be created and set — the environment and its agents retrieve them in their own `build_phase` via `uvm_config_db::get()`. This top-down configuration flow ensures that by the time any component builds its children, all relevant configuration (active/passive mode, virtual interfaces, sequence selection) is already available.

### Q3: Why do we avoid putting stimulus directly inside the test?
**Answer:** Embedding stimulus code directly in a test makes the test monolithic and impossible to reuse. If stimulus is encapsulated in sequences, the same sequence can be called from multiple tests, randomized independently, layered in virtual sequences, and combined with other sequences. The test then becomes a thin coordination layer — "which sequences to run and in what order" — while the actual stimulus logic lives in reusable sequence classes. This separation is the foundation of coverage-driven re-use in UVM.

---

## Coding Tasks

### Task 1
Create a test that instantiates an environment, sets a configuration field, and starts a virtual sequence.

```systemverilog
class ch16_test extends uvm_test;
  `uvm_component_utils(ch16_test)

  my_env env;

  function new(string name = "ch16_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info(get_name(), "build_phase: creating environment", UVM_MEDIUM)
    // Set configuration before env builds
    uvm_config_db #(uvm_active_passive_enum)::set(
      this, "env.agt", "is_active", UVM_ACTIVE);
    env = my_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    my_vseq vseq;
    phase.raise_objection(this);
    `uvm_info(get_name(), "run_phase: starting virtual sequence", UVM_MEDIUM)
    vseq = my_vseq::type_id::create("vseq");
    vseq.start(null);  // virtual sequence with null sequencer
    `uvm_info(get_name(), "run_phase: complete", UVM_MEDIUM)
    phase.drop_objection(this);
  endtask
endclass
```

### Task 2
Add messages in build_phase and run_phase (shown above — messages added with `uvm_info`).

```systemverilog
function void build_phase(uvm_phase phase);
  super.build_phase(phase);
  `uvm_info(get_name(), ">>> TEST build_phase: configuring environment <<<", UVM_MEDIUM)
  env = my_env::type_id::create("env", this);
endfunction

task run_phase(uvm_phase phase);
  phase.raise_objection(this);
  `uvm_info(get_name(), ">>> TEST run_phase: stimulus starting <<<", UVM_MEDIUM)
  #100;
  `uvm_info(get_name(), ">>> TEST run_phase: stimulus complete <<<", UVM_MEDIUM)
  phase.drop_objection(this);
endtask
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
class my_test extends uvm_test;
  env e;
  function build_phase(phase);
    e = env::type_id::create("e");
  endfunction
endclass
```

**Bug:** Three errors: (1) Missing `` `uvm_component_utils(my_test) `` factory registration macro. (2) `function build_phase(phase)` is missing both the return type (`void`) and the argument type (`uvm_phase`). (3) `type_id::create()` for a component requires a second argument — the parent component handle (`this`).

**Fixed code:**
```systemverilog
class my_test extends uvm_test;
  `uvm_component_utils(my_test)        // Fixed: added factory registration

  env e;

  function new(string name = "my_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);  // Fixed: void return + uvm_phase type
    super.build_phase(phase);
    e = env::type_id::create("e", this);       // Fixed: added parent "this"
  endfunction
endclass
```

**Explanation:** `function void build_phase(uvm_phase phase)` is the correct signature — it returns nothing (`void`) and receives the phase object. Without the `uvm_phase` type on the argument, the compiler may accept it as `logic` and break phase scheduling. `type_id::create("name", this)` requires `this` as the parent so UVM can correctly build the component hierarchy used for config DB scoping, reporting, and phase control.
