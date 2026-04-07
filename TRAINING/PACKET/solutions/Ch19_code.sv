// Chapter 19 — UVM Reporting & Objections : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Task 1 — Component with uvm_info, uvm_warning, uvm_error
// Task 2 — Raise objection, wait 20 time units, drop objection
// Debug  — Fixed raise/drop_objection with (this) argument
// ============================================================
class report_demo extends uvm_component;
  `uvm_component_utils(report_demo)

  function new(string name = "report_demo", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    // ---- Debug Fix ----
    // BROKEN:  phase.raise_objection;
    // FIXED:
    phase.raise_objection(this, "report_demo starting work");  // Fixed: (this) arg

    // ---- Task 1: Reporting macros ----
    `uvm_info("DEMO",    "INFO:    This is an informational message (UVM_MEDIUM)", UVM_MEDIUM)
    `uvm_info("DEMO",    "INFO:    High-verbosity message (UVM_HIGH)", UVM_HIGH)
    `uvm_warning("DEMO", "WARNING: Potential issue — check this condition!")
    `uvm_error("DEMO",   "ERROR:   Non-fatal error — simulation continues")
    // `uvm_fatal would stop simulation — shown as comment:
    // `uvm_fatal("DEMO", "FATAL:   Simulation stops immediately")

    // ---- Task 2: Wait 20 time units then drop ----
    `uvm_info(get_name(), "Waiting 20 time units (Task 2)...", UVM_MEDIUM)
    #20;
    `uvm_info(get_name(), "20 time units elapsed — dropping objection", UVM_MEDIUM)

    // ---- Debug Fix ----
    // BROKEN:  phase.drop_objection;
    // FIXED:
    phase.drop_objection(this, "report_demo done");  // Fixed: (this) arg
  endtask
endclass

// ============================================================
// Test
// ============================================================
class ch19_test extends uvm_test;
  `uvm_component_utils(ch19_test)

  report_demo comp;

  function new(string name = "ch19_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    comp = report_demo::type_id::create("comp", this);
  endfunction

  // Demonstrate per-component verbosity control
  function void start_of_simulation_phase(uvm_phase phase);
    // Allow HIGH verbosity messages from report_demo
    comp.set_report_verbosity_level(UVM_HIGH);
    `uvm_info(get_name(), "Verbosity set to UVM_HIGH for comp", UVM_MEDIUM)
  endfunction

  task run_phase(uvm_phase phase);
    `uvm_info(get_name(), "ch19_test run_phase: waiting for comp", UVM_MEDIUM)
    // comp raises/drops its own objection
  endtask
endclass

module ch19_top;
  initial run_test("ch19_test");
endmodule
