// Chapter 13 — UVM Monitor & Analysis Ports : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Shared packet type
// ============================================================
class bus_pkt extends uvm_sequence_item;
  `uvm_object_utils(bus_pkt)

  bit [7:0] addr;
  bit [7:0] data;

  function new(string name = "bus_pkt");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("addr=0x%0h  data=0x%0h", addr, data);
  endfunction
endclass

// ============================================================
// Shared interface
// ============================================================
interface bus_if (input logic clk);
  logic        valid;
  logic [7:0]  addr;
  logic [7:0]  data;
endinterface

// ============================================================
// Task 1 — Monitor that samples signals and writes to ap
// ============================================================
class bus_monitor extends uvm_monitor;
  `uvm_component_utils(bus_monitor)

  uvm_analysis_port #(bus_pkt) ap;
  virtual bus_if vif;

  function new(string name = "bus_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db #(virtual bus_if)::get(this, "", "vif", vif))
      `uvm_fatal("CFG", "bus_monitor: could not get vif from config DB")
  endfunction

  task run_phase(uvm_phase phase);
    bus_pkt pkt;
    forever begin
      @(posedge vif.clk);
      if (vif.valid) begin
        pkt = bus_pkt::type_id::create("pkt");
        pkt.addr = vif.addr;
        pkt.data = vif.data;
        `uvm_info("MON", $sformatf("Observed: %s", pkt.convert2string()), UVM_MEDIUM)
        ap.write(pkt);    // Fixed debug pattern: write() is a method call
      end
    end
  endtask
endclass

// ============================================================
// Task 2 — Subscriber that prints received packets
// ============================================================
class bus_subscriber extends uvm_subscriber #(bus_pkt);
  `uvm_component_utils(bus_subscriber)

  function new(string name = "bus_subscriber", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void write(bus_pkt pkt);
    `uvm_info("SUB", $sformatf("Received: %s", pkt.convert2string()), UVM_MEDIUM)
  endfunction
endclass

// ============================================================
// Test environment to wire monitor and subscriber
// ============================================================
class ch13_env extends uvm_env;
  `uvm_component_utils(ch13_env)

  bus_monitor    mon;
  bus_subscriber sub;

  function new(string name = "ch13_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = bus_monitor::type_id::create("mon", this);
    sub = bus_subscriber::type_id::create("sub", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    mon.ap.connect(sub.analysis_export);
  endfunction
endclass

class ch13_test extends uvm_test;
  `uvm_component_utils(ch13_test)

  ch13_env env;

  function new(string name = "ch13_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = ch13_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    #200;
    phase.drop_objection(this);
  endtask
endclass

module ch13_top;
  logic clk = 0;
  always #5 clk = ~clk;

  bus_if bif (.clk(clk));

  initial begin
    uvm_config_db #(virtual bus_if)::set(null, "uvm_test_top.*", "vif", bif);
    bif.valid = 0; bif.addr = 0; bif.data = 0;

    @(posedge clk); bif.valid = 1; bif.addr = 8'hA5; bif.data = 8'h3C;
    @(posedge clk); bif.valid = 1; bif.addr = 8'hB2; bif.data = 8'hF1;
    @(posedge clk); bif.valid = 0;
    @(posedge clk); bif.valid = 1; bif.addr = 8'h01; bif.data = 8'hFF;
    @(posedge clk); bif.valid = 0;

    run_test("ch13_test");
  end
endmodule
