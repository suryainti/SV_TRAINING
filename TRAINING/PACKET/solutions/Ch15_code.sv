// Chapter 15 — UVM Environment & Scoreboard : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Sequence item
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
// Task 2 — Scoreboard with analysis export and comparison logic
// ============================================================
class my_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(my_scoreboard)

  uvm_analysis_imp #(my_item, my_scoreboard) analysis_export;

  my_item exp_queue[$];
  int     pass_count;
  int     fail_count;

  function new(string name = "my_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    pass_count = 0;
    fail_count = 0;
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
  endfunction

  // Called automatically when monitor writes a packet
  function void write(my_item observed);
    my_item expected;
    if (exp_queue.size() == 0) begin
      `uvm_warning("SB", "No expected packet to compare against")
      return;
    end
    expected = exp_queue.pop_front();
    if (observed.addr === expected.addr && observed.data === expected.data) begin
      `uvm_info("SB", $sformatf("PASS: %s", observed.convert2string()), UVM_MEDIUM)
      pass_count++;
    end else begin
      `uvm_error("SB", $sformatf(
        "MISMATCH! exp=(%s) obs=(%s)",
        expected.convert2string(), observed.convert2string()))
      fail_count++;
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB", $sformatf("=== Scoreboard Results: PASS=%0d  FAIL=%0d ===",
              pass_count, fail_count), UVM_NONE)
  endfunction
endclass

// ============================================================
// Monitor stub with analysis port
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
    forever #20;  // stub: actual sampling omitted for brevity
  endtask
endclass

// ============================================================
// Agent stub
// ============================================================
class my_agent extends uvm_agent;
  `uvm_component_utils(my_agent)
  my_monitor mon;
  uvm_analysis_port #(my_item) ap;
  function new(string name = "my_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = my_monitor::type_id::create("mon", this);
  endfunction
  function void connect_phase(uvm_phase phase);
    ap = mon.ap;
  endfunction
endclass

// ============================================================
// Task 1 — Environment connecting agent and scoreboard
// ============================================================
class my_env extends uvm_env;
  `uvm_component_utils(my_env)

  my_agent      agt;
  my_scoreboard sb;

  function new(string name = "my_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agt = my_agent::type_id::create("agt", this);
    sb  = my_scoreboard::type_id::create("sb",  this);
  endfunction

  function void connect_phase(uvm_phase phase);
    // Fixed debug: was "sb.exp" — corrected to "sb.analysis_export"
    agt.mon.ap.connect(sb.analysis_export);
  endfunction
endclass

// ============================================================
// Test
// ============================================================
class ch15_test extends uvm_test;
  `uvm_component_utils(ch15_test)

  my_env env;

  function new(string name = "ch15_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = my_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    my_item exp_pkt, obs_pkt;
    phase.raise_objection(this);

    // Inject expected and observed packets into scoreboard directly
    exp_pkt = my_item::type_id::create("exp");
    exp_pkt.addr = 8'hA5; exp_pkt.data = 8'h3C;
    env.sb.exp_queue.push_back(exp_pkt);

    obs_pkt = my_item::type_id::create("obs");
    obs_pkt.addr = 8'hA5; obs_pkt.data = 8'h3C;
    env.sb.write(obs_pkt);  // simulate monitor write

    // Mismatch scenario
    exp_pkt = my_item::type_id::create("exp2");
    exp_pkt.addr = 8'hBB; exp_pkt.data = 8'hFF;
    env.sb.exp_queue.push_back(exp_pkt);

    obs_pkt = my_item::type_id::create("obs2");
    obs_pkt.addr = 8'hBB; obs_pkt.data = 8'h00;   // data mismatch
    env.sb.write(obs_pkt);

    phase.drop_objection(this);
  endtask
endclass

module ch15_top;
  initial run_test("ch15_test");
endmodule
