// Chapter 11 — UVM Sequences Deep Dive : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Sequence item
// ============================================================
class router_pkt extends uvm_sequence_item;
  `uvm_object_utils(router_pkt)

  rand bit [7:0] addr;
  rand bit [7:0] data;

  function new(string name = "router_pkt");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("addr=0x%0h  data=0x%0h", addr, data);
  endfunction
endclass

// ============================================================
// Task 1 — router_smoke_seq
// ============================================================
class router_smoke_seq extends uvm_sequence #(router_pkt);
  `uvm_object_utils(router_smoke_seq)

  function new(string name = "router_smoke_seq");
    super.new(name);
  endfunction

  task body();
    router_pkt pkt;
    pkt = router_pkt::type_id::create("pkt");
    start_item(pkt);
    assert(pkt.randomize()) else `uvm_fatal("RAND", "router_pkt randomize failed");
    `uvm_info("SMOKE_SEQ", $sformatf("Sending: %s", pkt.convert2string()), UVM_MEDIUM)
    finish_item(pkt);
  endtask
endclass

// ============================================================
// Task 2 — Virtual sequencer and virtual sequence
// ============================================================
class router_vseqr extends uvm_sequencer;
  `uvm_component_utils(router_vseqr)

  uvm_sequencer #(router_pkt) rtr_seqr;

  function new(string name = "router_vseqr", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass

class router_virtual_seq extends uvm_sequence;
  `uvm_object_utils(router_virtual_seq)

  router_vseqr vseqr;

  function new(string name = "router_virtual_seq");
    super.new(name);
  endfunction

  task body();
    router_smoke_seq smoke;
    `uvm_info("VSEQ", "Virtual sequence: BEFORE smoke seq", UVM_MEDIUM)
    smoke = router_smoke_seq::type_id::create("smoke");
    smoke.start(vseqr.rtr_seqr);
    `uvm_info("VSEQ", "Virtual sequence: AFTER smoke seq", UVM_MEDIUM)
  endtask
endclass

// ============================================================
// Debug Challenge — Fixed sequence (backtick + semicolon + type param)
// ============================================================
class my_item extends uvm_sequence_item;
  `uvm_object_utils(my_item)
  rand bit [7:0] data;
  function new(string name = "my_item"); super.new(name); endfunction
endclass

class my_seq extends uvm_sequence #(my_item);  // Fixed: typed parameter
  `uvm_object_utils(my_seq)

  function new(string name = "my_seq");
    super.new(name);
  endfunction

  task body();
    `uvm_do(req)   // Fixed: backtick added; semicolon added
  endtask
endclass

// ============================================================
// Minimal driver to pair with the sequencer for testing
// ============================================================
class rtr_driver extends uvm_driver #(router_pkt);
  `uvm_component_utils(rtr_driver)

  function new(string name = "rtr_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    router_pkt pkt;
    forever begin
      seq_item_port.get_next_item(pkt);
      `uvm_info("DRV", $sformatf("Driving: %s", pkt.convert2string()), UVM_HIGH)
      #10;
      seq_item_port.item_done();
    end
  endtask
endclass

// ============================================================
// Test
// ============================================================
class ch11_test extends uvm_test;
  `uvm_component_utils(ch11_test)

  uvm_sequencer #(router_pkt) seqr;
  rtr_driver                   drv;

  function new(string name = "ch11_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr = uvm_sequencer #(router_pkt)::type_id::create("seqr", this);
    drv  = rtr_driver::type_id::create("drv", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction

  task run_phase(uvm_phase phase);
    router_smoke_seq smoke;
    phase.raise_objection(this);
    smoke = router_smoke_seq::type_id::create("smoke");
    smoke.start(seqr);
    phase.drop_objection(this);
  endtask
endclass

module ch11_top;
  initial run_test("ch11_test");
endmodule
