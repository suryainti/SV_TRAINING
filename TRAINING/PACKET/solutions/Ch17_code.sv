// Chapter 17 — UVM Factory & Config DB : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Shared types
// ============================================================
class my_item extends uvm_sequence_item;
  `uvm_object_utils(my_item)
  rand bit [7:0] addr;
  rand bit [7:0] data;
  function new(string name = "my_item"); super.new(name); endfunction
endclass

interface bus_if (input logic clk);
  logic [7:0] addr;
  logic [7:0] data;
  logic       valid;
endinterface

// ============================================================
// Task 1 — Base driver and coverage-enhanced override
// ============================================================
class router_driver extends uvm_driver #(my_item);
  `uvm_component_utils(router_driver)

  virtual bus_if vif;

  function new(string name = "router_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Task 2: retrieve virtual interface from config DB
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual bus_if)::get(this, "", "vif", vif))
      `uvm_fatal("CFG", "router_driver: cannot get vif from config DB")
  endfunction

  task run_phase(uvm_phase phase);
    my_item req;
    forever begin
      seq_item_port.get_next_item(req);
      `uvm_info("DRV", $sformatf("Driving addr=0x%0h", req.addr), UVM_MEDIUM)
      #10;
      seq_item_port.item_done();
    end
  endtask
endclass

// Coverage-enhanced driver override
class router_driver_cov extends router_driver;
  `uvm_component_utils(router_driver_cov)

  covergroup drv_cg;
    // Coverage on driven addresses would be added here
  endgroup

  function new(string name = "router_driver_cov", uvm_component parent = null);
    super.new(name, parent);
    drv_cg = new();
  endfunction

  task run_phase(uvm_phase phase);
    my_item req;
    forever begin
      seq_item_port.get_next_item(req);
      `uvm_info("DRV_COV", $sformatf("Coverage-enhanced driving addr=0x%0h",
                req.addr), UVM_MEDIUM)
      drv_cg.sample();
      #10;
      seq_item_port.item_done();
    end
  endtask
endclass

// ============================================================
// Minimal environment
// ============================================================
class my_env extends uvm_env;
  `uvm_component_utils(my_env)

  router_driver                drv;
  uvm_sequencer #(my_item)     seqr;

  function new(string name = "my_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seqr = uvm_sequencer #(my_item)::type_id::create("seqr", this);
    drv  = router_driver::type_id::create("drv",  this);  // factory may override
  endfunction

  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction
endclass

// ============================================================
// Smoke sequence
// ============================================================
class smoke_seq extends uvm_sequence #(my_item);
  `uvm_object_utils(smoke_seq)
  function new(string name = "smoke_seq"); super.new(name); endfunction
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
// Test — Task 1: factory override; Task 2: config DB; Debug fix
// ============================================================
class ch17_test extends uvm_test;
  `uvm_component_utils(ch17_test)

  my_env env;
  int    val_retrieved;

  function new(string name = "ch17_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Task 1: Override router_driver with coverage version
    router_driver::type_id::set_type_override(router_driver_cov::get_type());
    `uvm_info(get_name(), "Factory override: router_driver -> router_driver_cov", UVM_MEDIUM)

    // Debug Fix: correct config DB set argument order
    // BROKEN:  uvm_config_db#(int)::set("*", this, "val", 5);
    // FIXED:
    uvm_config_db #(int)::set(this, "*", "val", 5);  // context first

    env = my_env::type_id::create("env", this);

    // Retrieve the value we just set
    if (uvm_config_db #(int)::get(this, "*", "val", val_retrieved))
      `uvm_info(get_name(), $sformatf("Config DB retrieved val = %0d", val_retrieved), UVM_MEDIUM)
  endfunction

  task run_phase(uvm_phase phase);
    smoke_seq seq;
    phase.raise_objection(this);
    seq = smoke_seq::type_id::create("seq");
    seq.start(env.seqr);
    phase.drop_objection(this);
  endtask
endclass

// ============================================================
// Top module: set virtual interface in config DB (Task 2)
// ============================================================
module ch17_top;
  logic clk = 0;
  always #5 clk = ~clk;

  bus_if bif (.clk(clk));

  initial begin
    // Task 2: set virtual interface before run_test
    uvm_config_db #(virtual bus_if)::set(null, "uvm_test_top.env.drv", "vif", bif);
    run_test("ch17_test");
  end
endmodule
