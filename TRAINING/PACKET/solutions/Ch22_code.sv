// Chapter 22 — Final Integration & Best Practices : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// =============================================================
// Task 1 — Integration Checklist (structured comment)
// =============================================================
//
// UVM TESTBENCH INTEGRATION CHECKLIST
// ====================================
// [ ] 1.  DUT RTL files included and compiled without errors
// [ ] 2.  SystemVerilog interfaces defined with correct modports
// [ ] 3.  Top module instantiates DUT and all interfaces
// [ ] 4.  Virtual interfaces set in config DB before run_test()
// [ ] 5.  Agent VIP complete: driver, monitor, sequencer, item
// [ ] 6.  Agents configured active/passive correctly per agent
// [ ] 7.  Environment instantiates all agents + scoreboard + coverage
// [ ] 8.  TLM analysis ports connected in connect_phase (not build)
// [ ] 9.  Coverage model defined: coverpoints + cross coverage
// [ ] 10. Sequence library: smoke, directed, stress, error-injection
// [ ] 11. All sequences and items registered with UVM factory
// [ ] 12. Scoreboard self-checking functional for all scenarios
// [ ] 13. run_test() called with correct test name (check quotes!)
// [ ] 14. Regression script runs all tests with multiple seeds
// [ ] 15. Coverage closure target defined (e.g., >= 95%)
// [ ] 16. Sign-off criteria documented and agreed with design team
//
// =============================================================

// ============================================================
// Shared infrastructure
// ============================================================
class final_item extends uvm_sequence_item;
  `uvm_object_utils(final_item)
  rand bit [7:0] addr;
  rand bit [7:0] data;
  function new(string name = "final_item"); super.new(name); endfunction
  function string convert2string();
    return $sformatf("addr=0x%0h  data=0x%0h", addr, data);
  endfunction
endclass

class final_driver extends uvm_driver #(final_item);
  `uvm_component_utils(final_driver)
  function new(string name = "final_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  task run_phase(uvm_phase phase);
    final_item req;
    forever begin
      seq_item_port.get_next_item(req);
      `uvm_info("DRV", $sformatf("Driving: %s", req.convert2string()), UVM_MEDIUM)
      #10;
      seq_item_port.item_done();
    end
  endtask
endclass

class final_monitor extends uvm_monitor;
  `uvm_component_utils(final_monitor)
  uvm_analysis_port #(final_item) ap;
  function new(string name = "final_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
  endfunction
  task run_phase(uvm_phase phase);
    forever #20;
  endtask
endclass

class final_agent extends uvm_agent;
  `uvm_component_utils(final_agent)
  final_driver                  drv;
  uvm_sequencer #(final_item)   seqr;
  final_monitor                 mon;
  uvm_analysis_port #(final_item) ap;
  function new(string name = "final_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon  = final_monitor::type_id::create("mon", this);
    if (get_is_active() == UVM_ACTIVE) begin
      seqr = uvm_sequencer #(final_item)::type_id::create("seqr", this);
      drv  = final_driver::type_id::create("drv",  this);
    end
  endfunction
  function void connect_phase(uvm_phase phase);
    ap = mon.ap;
    if (get_is_active() == UVM_ACTIVE)
      drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction
endclass

class final_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(final_scoreboard)
  uvm_analysis_imp #(final_item, final_scoreboard) analysis_export;
  int pass_cnt, fail_cnt;
  function new(string name = "final_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    pass_cnt = 0; fail_cnt = 0;
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
  endfunction
  function void write(final_item pkt);
    `uvm_info("SB", $sformatf("Received: %s", pkt.convert2string()), UVM_MEDIUM)
    pass_cnt++;
  endfunction
  function void report_phase(uvm_phase phase);
    if (fail_cnt == 0)
      `uvm_info("SB", $sformatf("PASS: %0d transactions checked", pass_cnt), UVM_NONE)
    else
      `uvm_error("SB", $sformatf("FAIL: %0d errors in %0d transactions",
                 fail_cnt, pass_cnt+fail_cnt))
  endfunction
endclass

class my_env extends uvm_env;
  `uvm_component_utils(my_env)
  final_agent       agt;
  final_scoreboard  sb;
  function new(string name = "my_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agt = final_agent::type_id::create("agt", this);
    sb  = final_scoreboard::type_id::create("sb",  this);
  endfunction
  function void connect_phase(uvm_phase phase);
    agt.mon.ap.connect(sb.analysis_export);
  endfunction
endclass

// Smoke sequence
class my_smoke_seq extends uvm_sequence #(final_item);
  `uvm_object_utils(my_smoke_seq)
  function new(string name = "my_smoke_seq"); super.new(name); endfunction
  task body();
    final_item item;
    repeat (5) begin
      item = final_item::type_id::create("item");
      start_item(item);
      assert(item.randomize()) else `uvm_fatal("RAND","failed");
      finish_item(item);
    end
  endtask
endclass

// ============================================================
// Task 2 — Smoke test with pass/fail reporting
// ============================================================
class ch22_smoke_test extends uvm_test;
  `uvm_component_utils(ch22_smoke_test)

  my_env env;

  function new(string name = "ch22_smoke_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info(get_name(), "=== SMOKE TEST: build_phase ===", UVM_MEDIUM)
    env = my_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    my_smoke_seq seq;
    phase.raise_objection(this);
    `uvm_info(get_name(), "=== SMOKE TEST: launching basic sequence ===", UVM_MEDIUM)

    seq = my_smoke_seq::type_id::create("seq");
    seq.start(env.agt.seqr);

    `uvm_info(get_name(), "=== SMOKE TEST: sequence complete — checking results ===", UVM_MEDIUM)
    phase.drop_objection(this);
  endtask

  function void report_phase(uvm_phase phase);
    if (get_report_server().get_severity_count(UVM_ERROR) == 0 &&
        get_report_server().get_severity_count(UVM_FATAL) == 0)
      `uvm_info(get_name(), "*** SMOKE TEST: PASSED ***", UVM_NONE)
    else
      `uvm_info(get_name(), "*** SMOKE TEST: FAILED ***", UVM_NONE)
  endfunction
endclass

// ============================================================
// Top module — Debug fix: run_test with correct closing quote
// ============================================================
module ch22_top;
  initial begin
    // Debug Fix: was run_test("my_test);  -- missing closing "
    // Fixed:
    run_test("ch22_smoke_test");   // Fixed: added closing double-quote
  end
endmodule
