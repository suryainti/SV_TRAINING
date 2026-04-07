# Chapter 17 — UVM Factory & Config DB : Solutions

## Conceptual Questions

### Q1: What is the purpose of the UVM factory?
**Answer:** The UVM factory is a global object registry that decouples object creation from the code that requests it. Components and objects register themselves using `` `uvm_component_utils `` / `` `uvm_object_utils `` macros. When any code calls `SomeClass::type_id::create(...)`, the factory intercepts the request and can substitute a different (derived) class without changing the calling code. This enables **overrides** — substituting a coverage-enabled driver for a basic driver, or a bus-error-injection packet for a normal packet — purely through test configuration.

### Q2: What is the difference between type override and instance override?
**Answer:** A **type override** (`set_type_override_by_type`) replaces every instance of a class throughout the entire testbench with the substitute class. A **instance override** (`set_inst_override_by_type`) replaces only specific instances identified by their hierarchical path string (e.g., `"uvm_test_top.env.agt.drv"`). Use type overrides for global substitutions (e.g., replace all drivers with a coverage-collecting version). Use instance overrides for targeted substitutions (e.g., inject errors on only one of four agents in a multi-agent environment).

### Q3: Why is the config DB preferred over global variables?
**Answer:** The UVM config DB provides **hierarchical scoping** — a value set at a given path is visible only to components at or below that path, preventing accidental cross-contamination between testbench components. Unlike global variables, config DB entries are type-safe, named, and dynamically set/get, supporting clean parameterisation of reusable VIPs. Global variables create tight coupling, are error-prone in multi-agent environments, and cannot be overridden on a per-instance basis. Config DB also supports virtual interface passing, which is the standard mechanism for connecting RTL signals to UVM components.

---

## Coding Tasks

### Task 1
Use the factory to override `router_driver` with `router_driver_cov`.

```systemverilog
// In the test's build_phase:
function void build_phase(uvm_phase phase);
  super.build_phase(phase);
  // Type override: everywhere router_driver is created, use router_driver_cov
  router_driver::type_id::set_type_override(router_driver_cov::get_type());

  env = my_env::type_id::create("env", this);
endfunction
```

### Task 2
Use config DB to set a virtual interface and retrieve it inside the driver.

```systemverilog
// In top module: set the virtual interface
module ch17_top;
  logic clk = 0;
  always #5 clk = ~clk;
  bus_if bif (.clk(clk));

  initial begin
    // Set virtual interface into config DB for all components
    uvm_config_db #(virtual bus_if)::set(null, "uvm_test_top.*", "vif", bif);
    run_test("ch17_test");
  end
endmodule

// In the driver: retrieve the virtual interface
class router_driver extends uvm_driver #(my_item);
  `uvm_component_utils(router_driver)

  virtual bus_if vif;

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual bus_if)::get(this, "", "vif", vif))
      `uvm_fatal("CFG", "Cannot get vif from config DB")
  endfunction
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
uvm_config_db#(int)::set("*", this, "val", 5);
```

**Bug:** The argument order for `uvm_config_db::set()` is wrong. The correct signature is `set(uvm_component context, string inst_name, string field_name, T value)`. The first argument must be the context component (`this`), not the instance path string.

**Fixed code:**
```systemverilog
uvm_config_db #(int)::set(this, "*", "val", 5);
// Fixed: context (this) is first, inst_name ("*") is second
```

**Explanation:** `uvm_config_db::set(context, inst_name, field_name, value)` — the `context` is a `uvm_component` handle (usually `this`) that anchors the path. The `inst_name` is a string (possibly with wildcards) relative to the context. Passing a string literal as the first argument and `this` as the second reverses the meaning, causing the DB entry to be stored under the wrong path and never retrieved by the intended component. The fixed version correctly sets `val=5` relative to `this` component's scope, matching it to any child `"*"` below.
