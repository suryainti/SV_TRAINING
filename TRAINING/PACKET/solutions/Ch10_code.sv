// Chapter 10 — UVM Phases : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Task 1 & Task 2 — Component with all three phases + objections
// ============================================================
class phase_demo_comp extends uvm_component;
  `uvm_component_utils(phase_demo_comp)

  function new(string name = "phase_demo_comp", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Task 1: build_phase message
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info(get_name(), ">>> build_phase: hierarchy instantiation <<<", UVM_MEDIUM)
  endfunction

  // Task 1: connect_phase message
  function void connect_phase(uvm_phase phase);
    `uvm_info(get_name(), ">>> connect_phase: TLM port connections <<<", UVM_MEDIUM)
  endfunction

  // Task 1 & 2: run_phase with objection raise/drop
  task run_phase(uvm_phase phase);
    phase.raise_objection(this, "phase_demo_comp starting work"); // Task 2 fixed
    `uvm_info(get_name(), ">>> run_phase: objection raised, running <<<", UVM_MEDIUM)

    #50;
    `uvm_info(get_name(), ">>> run_phase: work complete <<<", UVM_MEDIUM)

    phase.drop_objection(this, "phase_demo_comp done");           // Task 2 fixed
    `uvm_info(get_name(), ">>> run_phase: objection dropped <<<", UVM_MEDIUM)
  endtask
endclass

// ============================================================
// Top-level test that instantiates the component
// ============================================================
class ch10_test extends uvm_test;
  `uvm_component_utils(ch10_test)

  phase_demo_comp comp;

  function new(string name = "ch10_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    comp = phase_demo_comp::type_id::create("comp", this);
    `uvm_info(get_name(), "build_phase: comp created", UVM_MEDIUM)
  endfunction

  function void connect_phase(uvm_phase phase);
    `uvm_info(get_name(), "connect_phase: nothing to connect in this example", UVM_MEDIUM)
  endfunction

  // ============================================================
  // Debug Challenge — Fixed run_phase signature and objection calls
  // ============================================================
  // The comp's run_phase already demonstrates the fix.
  // Shown here explicitly for clarity:
  //
  //   BROKEN:  task run_phase();
  //              phase.raise_objection;
  //              phase.drop_objection;
  //            endtask
  //
  //   FIXED:   task run_phase(uvm_phase phase);
  //              phase.raise_objection(this);
  //              phase.drop_objection(this);
  //            endtask

  task run_phase(uvm_phase phase);
    `uvm_info(get_name(), "ch10_test run_phase: test is running", UVM_MEDIUM)
    // No objection here; comp raises its own objection
  endtask
endclass

module ch10_top;
  initial run_test("ch10_test");
endmodule
