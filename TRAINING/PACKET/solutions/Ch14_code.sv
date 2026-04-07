// Chapter 14 — UVM Agent Architecture : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Shared sequence item
// ============================================================
class my_item extends uvm_sequence_item;
  `uvm_object_utils(my_item)
  rand bit [7:0] addr;
  rand bit [7:0] data;
  function new(string name = "my_item"); super.new(name); endfunction
  function string convert2string();
    return $sformatf("addr=0x%0h  data=0x%0h", addr, data);
  endfunction
endclass

// ============================================================
// Driver stub
// ============================================================
class my_driver extends uvm_driver #(my_item);
  `uvm_component_utils(my_driver)
  function new(string name = "my_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  task run_phase(uvm_phase phase);
    my_item req;
    forever begin
      seq_item_port.get_next_item(req);
      `uvm_info("DRV", $sformatf("Driving: %s", req.convert2string()), UVM_MEDIUM)
      #10;
      seq_item_port.item_done();
    end
  endtask
endclass

// ============================================================
// Monitor stub
// ============================================================
class my_monitor extends uvm_monitor;
  `uvm_component_utils(my_monitor)
  uvm_analysis_port #(my_item) ap;
  function new(string name = "my_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
  endfunction
  task run_phase(uvm_phase phase);
    `uvm_info("MON", "Monitor running (passive observe)", UVM_MEDIUM)
    forever #20;
  endtask
endclass

// ============================================================
// Task 1 & Task 2 — Agent with is_active support
// ============================================================
class my_agent extends uvm_agent;
  `uvm_component_utils(my_agent)

  my_driver                drv;
  uvm_sequencer #(my_item) seqr;
  my_monitor               mon;

  uvm_analysis_port #(my_item) ap;  // forwarded from monitor

  function new(string name = "my_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    // Task 2: read is_active from config DB
    uvm_active_passive_enum is_active_cfg = UVM_ACTIVE;
    void'(uvm_config_db #(uvm_active_passive_enum)::get(
          this, "", "is_active", is_active_cfg));
    set_is_active(is_active_cfg);

    super.build_phase(phase);

    mon = my_monitor::type_id::create("mon", this);

    // Debug Fix: begin/end ensures BOTH lines are conditional
    if (get_is_active() == UVM_ACTIVE) begin   // Fixed: added begin/end
      drv  = my_driver::type_id::create("drv",   this);
      seqr = uvm_sequencer #(my_item)::type_id::create("seqr", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    ap = mon.ap;  // expose monitor analysis port upward
    if (get_is_active() == UVM_ACTIVE)
      drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction
endclass

// ============================================================
// Smoke sequence
// ============================================================
class my_smoke_seq extends uvm_sequence #(my_item);
  `uvm_object_utils(my_smoke_seq)
  function new(string name = "my_smoke_seq"); super.new(name); endfunction
  task body();
    my_item item;
    repeat (3) begin
      item = my_item::type_id::create("item");
      start_item(item);
      assert(item.randomize()) else `uvm_fatal("RAND","failed");
      finish_item(item);
    end
  endtask
endclass

// ============================================================
// Test
// ============================================================
class ch14_test extends uvm_test;
  `uvm_component_utils(ch14_test)

  my_agent agt;

  function new(string name = "ch14_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_config_db #(uvm_active_passive_enum)::set(
      this, "agt", "is_active", UVM_ACTIVE);
    agt = my_agent::type_id::create("agt", this);
  endfunction

  task run_phase(uvm_phase phase);
    my_smoke_seq seq;
    phase.raise_objection(this);
    seq = my_smoke_seq::type_id::create("seq");
    seq.start(agt.seqr);
    phase.drop_objection(this);
  endtask
endclass

module ch14_top;
  initial run_test("ch14_test");
endmodule
