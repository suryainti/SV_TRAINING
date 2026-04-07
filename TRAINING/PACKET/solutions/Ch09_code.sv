// Chapter 09 — UVM Basics : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Task 1 & Task 2 — Sequence item with factory registration
// ============================================================
class my_seq_item extends uvm_sequence_item;
  `uvm_object_utils(my_seq_item)

  rand bit [7:0] addr;
  rand bit [7:0] data;

  function new(string name = "my_seq_item");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("addr=0x%0h  data=0x%0h", addr, data);
  endfunction
endclass

// ============================================================
// Debug Challenge — Fixed sequence item (backtick + name + new)
// ============================================================
class my_item extends uvm_sequence_item;
  `uvm_object_utils(my_item)    // Fixed: added backtick and class name arg

  rand bit [7:0] a;

  function new(string name = "my_item");  // Fixed: added constructor
    super.new(name);
  endfunction
endclass

// ============================================================
// Top-level test to exercise both classes
// ============================================================
class ch09_test extends uvm_test;
  `uvm_component_utils(ch09_test)

  function new(string name = "ch09_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    my_seq_item item;
    my_item     dbg_item;

    phase.raise_objection(this);

    // Task 1 & 2: factory creation and randomization
    $display("=== Task 1 & 2: my_seq_item ===");
    repeat (5) begin
      item = my_seq_item::type_id::create("item");
      assert(item.randomize()) else `uvm_fatal("RAND", "Randomization failed");
      `uvm_info("CH09", item.convert2string(), UVM_MEDIUM)
    end

    // Debug fix verification
    $display("=== Debug Fix: my_item ===");
    dbg_item = my_item::type_id::create("dbg_item");
    assert(dbg_item.randomize()) else `uvm_fatal("RAND", "Randomization failed");
    `uvm_info("CH09", $sformatf("my_item.a = 0x%0h", dbg_item.a), UVM_MEDIUM)

    phase.drop_objection(this);
  endtask
endclass

module ch09_top;
  initial run_test("ch09_test");
endmodule
