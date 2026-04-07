// Chapter 18 — UVM TLM : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Shared packet
// ============================================================
class my_pkt extends uvm_sequence_item;
  `uvm_object_utils(my_pkt)
  rand bit [7:0] addr;
  rand bit [7:0] data;
  function new(string name = "my_pkt"); super.new(name); endfunction
  function string convert2string();
    return $sformatf("addr=0x%0h  data=0x%0h", addr, data);
  endfunction
endclass

// ============================================================
// Task 1 — TLM FIFO: put and get
// ============================================================
class tlm_demo extends uvm_component;
  `uvm_component_utils(tlm_demo)

  uvm_tlm_fifo #(my_pkt) fifo;

  function new(string name = "tlm_demo", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fifo = new("fifo", this, 4);  // FIFO depth 4
  endfunction

  task run_phase(uvm_phase phase);
    my_pkt wr_pkt, rd_pkt;
    phase.raise_objection(this);

    // Write packets into FIFO
    repeat (3) begin
      wr_pkt = my_pkt::type_id::create("wr_pkt");
      assert(wr_pkt.randomize()) else `uvm_fatal("RAND","failed");
      // Debug Fix: was "fifo.put = pkt" — corrected to fifo.put(pkt)
      fifo.put(wr_pkt);
      `uvm_info("TLM", $sformatf("PUT: %s", wr_pkt.convert2string()), UVM_MEDIUM)
    end

    // Read packets from FIFO
    repeat (3) begin
      fifo.get(rd_pkt);
      `uvm_info("TLM", $sformatf("GET: %s", rd_pkt.convert2string()), UVM_MEDIUM)
    end

    phase.drop_objection(this);
  endtask
endclass

// ============================================================
// Task 2 — Monitor, scoreboard, analysis connection
// ============================================================
class tlm_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(tlm_scoreboard)

  uvm_analysis_imp #(my_pkt, tlm_scoreboard) analysis_export;
  int pkt_count;

  function new(string name = "tlm_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    pkt_count = 0;
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
  endfunction

  function void write(my_pkt pkt);
    pkt_count++;
    `uvm_info("SB", $sformatf("[%0d] Received: %s", pkt_count, pkt.convert2string()),
              UVM_MEDIUM)
  endfunction
endclass

class tlm_monitor extends uvm_monitor;
  `uvm_component_utils(tlm_monitor)

  uvm_analysis_port #(my_pkt) ap;

  function new(string name = "tlm_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
  endfunction

  task run_phase(uvm_phase phase);
    my_pkt pkt;
    // Simulate observed transactions
    repeat (4) begin
      #15;
      pkt = my_pkt::type_id::create("pkt");
      assert(pkt.randomize()) else `uvm_fatal("RAND","failed");
      `uvm_info("MON", $sformatf("Observed: %s", pkt.convert2string()), UVM_MEDIUM)
      ap.write(pkt);
    end
  endtask
endclass

// ============================================================
// Environment connecting monitor to scoreboard (Task 2)
// ============================================================
class tlm_env extends uvm_env;
  `uvm_component_utils(tlm_env)

  tlm_monitor    mon;
  tlm_scoreboard sb;
  tlm_demo       demo;

  function new(string name = "tlm_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon  = tlm_monitor::type_id::create("mon",  this);
    sb   = tlm_scoreboard::type_id::create("sb", this);
    demo = tlm_demo::type_id::create("demo",     this);
  endfunction

  function void connect_phase(uvm_phase phase);
    // Task 2: connect monitor analysis port to scoreboard analysis export
    mon.ap.connect(sb.analysis_export);
  endfunction
endclass

// ============================================================
// Test
// ============================================================
class ch18_test extends uvm_test;
  `uvm_component_utils(ch18_test)

  tlm_env env;

  function new(string name = "ch18_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = tlm_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    #200;
    phase.drop_objection(this);
  endtask
endclass

module ch18_top;
  initial run_test("ch18_test");
endmodule
