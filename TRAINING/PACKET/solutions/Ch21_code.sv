// Chapter 21 — Coverage-Driven Verification : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Shared packet
// ============================================================
class my_pkt extends uvm_sequence_item;
  `uvm_object_utils(my_pkt)
  rand bit [7:0] addr;
  rand bit [7:0] len;
  function new(string name = "my_pkt"); super.new(name); endfunction
  function string convert2string();
    return $sformatf("addr=0x%0h  len=%0d", addr, len);
  endfunction
endclass

// ============================================================
// Task 1 — Covergroup with coverpoints and cross coverage
// ============================================================
class cov_collector;
  bit [7:0] addr;
  bit [7:0] len;

  covergroup pkt_cg;
    cp_addr: coverpoint addr {
      bins zero      = {0};
      bins low       = {[1:63]};
      bins mid       = {[64:127]};
      bins high      = {[128:254]};
      bins max_val   = {255};
    }

    cp_len: coverpoint len {
      bins zero_len  = {0};
      bins short_pkt = {[1:10]};
      bins med_pkt   = {[11:100]};
      bins long_pkt  = {[101:255]};
    }

    // Cross: all combinations of addr_bin x len_bin
    ax_addr_len: cross cp_addr, cp_len;
  endgroup

  function new();
    pkt_cg = new();   // Debug fix pattern: must instantiate covergroup
  endfunction

  function void sample_pkt(bit [7:0] a, bit [7:0] l);
    addr = a;
    len  = l;
    pkt_cg.sample();
  endfunction

  function real get_coverage();
    return pkt_cg.get_coverage();
  endfunction
endclass

// ============================================================
// Debug Challenge — Fixed covergroup instantiation
// ============================================================
// BROKEN:  cg.sample()          -- cg is a type, not an instance
// FIXED:   cg cg_inst = new();  -- create an instance first
//          cg_inst.sample();    -- then call sample() on instance

// Demonstration class
class debug_cg_demo;
  bit [7:0] a;

  // covergroup definition (type)
  covergroup cg;
    coverpoint a;
  endgroup

  cg cg_inst;   // handle to covergroup instance

  function new();
    cg_inst = new();  // Fixed: instantiate — was missing
  endfunction

  function void do_sample(bit [7:0] val);
    a = val;
    cg_inst.sample();  // Fixed: sample() on instance, not type
  endfunction
endclass

// ============================================================
// Task 2 — Monitor that samples coverage on every observed pkt
// ============================================================
class cov_monitor extends uvm_monitor;
  `uvm_component_utils(cov_monitor)

  uvm_analysis_port #(my_pkt) ap;
  cov_collector cov;

  function new(string name = "cov_monitor", uvm_component parent = null);
    super.new(name, parent);
    cov = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
  endfunction

  task run_phase(uvm_phase phase);
    my_pkt pkt;
    forever begin
      #10;
      pkt = my_pkt::type_id::create("pkt");
      void'(pkt.randomize());
      // Task 2: sample coverage inside monitor
      cov.sample_pkt(pkt.addr, pkt.len);
      `uvm_info("MON", $sformatf("Observed+sampled: %s | cov=%.1f%%",
                pkt.convert2string(), cov.get_coverage()), UVM_HIGH)
      ap.write(pkt);
    end
  endtask
endclass

// ============================================================
// Test
// ============================================================
class ch21_test extends uvm_test;
  `uvm_component_utils(ch21_test)

  cov_monitor mon;
  debug_cg_demo dbg;

  function new(string name = "ch21_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = cov_monitor::type_id::create("mon", this);
    dbg = new();
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);

    // Debug fix demo
    repeat (5) begin
      dbg.do_sample($urandom_range(0,255));
    end
    `uvm_info(get_name(), "Debug fix: covergroup sampled on instance", UVM_MEDIUM)

    // Let monitor sample for some time
    #300;

    `uvm_info(get_name(),
      $sformatf("Final coverage: %.1f%%", mon.cov.get_coverage()), UVM_NONE)
    phase.drop_objection(this);
  endtask
endclass

module ch21_top;
  initial run_test("ch21_test");
endmodule
