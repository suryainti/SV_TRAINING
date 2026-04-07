// Chapter 12 — UVM Driver & Sequencer : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Shared sequence item
// ============================================================
class bus_seq_item extends uvm_sequence_item;
  `uvm_object_utils(bus_seq_item)

  rand bit [7:0] addr;
  rand bit [7:0] data;

  function new(string name = "bus_seq_item");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("addr=0x%0h  data=0x%0h", addr, data);
  endfunction
endclass

// ============================================================
// Task 1 — Driver: get_next_item -> drive -> item_done
// ============================================================
class bus_driver extends uvm_driver #(bus_seq_item);
  `uvm_component_utils(bus_driver)

  function new(string name = "bus_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);     // Fixed debug pattern: uvm_phase phase
    bus_seq_item req;
    forever begin
      seq_item_port.get_next_item(req);  // Fixed debug pattern: get_next_item
      drive(req);
      seq_item_port.item_done();         // Fixed debug pattern: item_done
    end
  endtask

  task drive(bus_seq_item item);
    `uvm_info("DRV", $sformatf("Driving: %s", item.convert2string()), UVM_MEDIUM)
    #10;
  endtask
endclass

// ============================================================
// Task 2 — Sequencer registered with factory
// ============================================================
class bus_sequencer extends uvm_sequencer #(bus_seq_item);
  `uvm_component_utils(bus_sequencer)

  function new(string name = "bus_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass

// ============================================================
// Simple smoke sequence to drive the bus
// ============================================================
class bus_smoke_seq extends uvm_sequence #(bus_seq_item);
  `uvm_object_utils(bus_smoke_seq)

  function new(string name = "bus_smoke_seq");
    super.new(name);
  endfunction

  task body();
    bus_seq_item item;
    repeat (5) begin
      item = bus_seq_item::type_id::create("item");
      start_item(item);
      assert(item.randomize()) else `uvm_fatal("RAND", "randomize failed");
      finish_item(item);
    end
  endtask
endclass

// ============================================================
// Test
// ============================================================
class ch12_test extends uvm_test;
  `uvm_component_utils(ch12_test)

  bus_sequencer seqr;
  bus_driver    drv;

  function new(string name = "ch12_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr = bus_sequencer::type_id::create("seqr", this);
    drv  = bus_driver::type_id::create("drv",  this);
  endfunction

  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction

  task run_phase(uvm_phase phase);
    bus_smoke_seq seq;
    phase.raise_objection(this);
    seq = bus_smoke_seq::type_id::create("seq");
    seq.start(seqr);
    phase.drop_objection(this);
  endtask
endclass

module ch12_top;
  initial run_test("ch12_test");
endmodule
