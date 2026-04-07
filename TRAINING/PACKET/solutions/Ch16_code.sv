// Chapter 16 — UVM Test Layer : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Minimal environment stub
// ============================================================
class my_env extends uvm_env;
  `uvm_component_utils(my_env)
  function new(string name = "my_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info(get_name(), "my_env build_phase: env built", UVM_MEDIUM)
  endfunction
endclass

// ============================================================
// Minimal virtual sequence stub
// ============================================================
class my_vseq extends uvm_sequence;
  `uvm_object_utils(my_vseq)
  function new(string name = "my_vseq"); super.new(name); endfunction
  task body();
    `uvm_info("VSEQ", "Virtual sequence body executing", UVM_MEDIUM)
    #50;
    `uvm_info("VSEQ", "Virtual sequence body done", UVM_MEDIUM)
  endtask
endclass

// ============================================================
// Debug Challenge — Fixed test class
// ============================================================
class my_test_fixed extends uvm_test;
  `uvm_component_utils(my_test_fixed)    // Fixed: added factory macro

  my_env e;

  function new(string name = "my_test_fixed", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);  // Fixed: void + uvm_phase
    super.build_phase(phase);
    e = my_env::type_id::create("e", this);    // Fixed: added parent "this"
  endfunction
endclass

// ============================================================
// Task 1 & Task 2 — Full test with config, messages, sequence
// ============================================================
class ch16_test extends uvm_test;
  `uvm_component_utils(ch16_test)

  my_env env;

  function new(string name = "ch16_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Task 2: build_phase message + Task 1: configure and build env
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info(get_name(), ">>> TEST build_phase: configuring environment <<<", UVM_MEDIUM)
    // Task 1: set configuration field before env builds
    uvm_config_db #(int)::set(this, "env", "num_transactions", 10);
    env = my_env::type_id::create("env", this);
  endfunction

  // Task 1 & Task 2: run_phase starts virtual sequence
  task run_phase(uvm_phase phase);
    my_vseq vseq;
    phase.raise_objection(this);
    `uvm_info(get_name(), ">>> TEST run_phase: launching virtual sequence <<<", UVM_MEDIUM)

    vseq = my_vseq::type_id::create("vseq");
    vseq.start(null);

    `uvm_info(get_name(), ">>> TEST run_phase: stimulus complete <<<", UVM_MEDIUM)
    phase.drop_objection(this);
  endtask
endclass

module ch16_top;
  initial run_test("ch16_test");
endmodule
