// Chapter 20 — UVM Register Model (RGM) : Exercise Solutions
`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// Task 1 — Register definition: status_reg with ready + error fields
// ============================================================
class status_reg extends uvm_reg;
  `uvm_object_utils(status_reg)

  uvm_reg_field ready;
  uvm_reg_field error_f;   // named error_f to avoid keyword clash

  function new(string name = "status_reg");
    super.new(name, 8, UVM_NO_COVERAGE);  // 8-bit register
  endfunction

  virtual function void build();
    ready   = uvm_reg_field::type_id::create("ready");
    error_f = uvm_reg_field::type_id::create("error_f");

    // configure(parent, size_bits, lsb_pos, access, volatile, reset_val,
    //           has_reset, is_rand, individually_accessible)
    ready.configure(this, 1, 0, "RO", 1, 1'b0, 1, 0, 0);   // bit[0] read-only
    error_f.configure(this, 1, 1, "RW", 1, 1'b0, 1, 0, 0);  // bit[1] read-write
  endfunction
endclass

// ============================================================
// Task 1 — Register block containing status_reg
// ============================================================
class my_reg_block extends uvm_reg_block;
  `uvm_object_utils(my_reg_block)

  status_reg status;

  function new(string name = "my_reg_block");
    super.new(name, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    default_map = create_map("default_map", 'h0, 1, UVM_LITTLE_ENDIAN);

    status = status_reg::type_id::create("status");
    status.build();
    status.configure(this, null, "");
    default_map.add_reg(status, 'h00, "RW");

    lock_model();  // finalise the address map
  endfunction
endclass

// ============================================================
// Task 2 — Sequence that writes and reads back the register
// ============================================================
class reg_access_seq extends uvm_reg_sequence;
  `uvm_object_utils(reg_access_seq)

  my_reg_block rb;

  function new(string name = "reg_access_seq");
    super.new(name);
  endfunction

  task body();
    uvm_status_e   status;
    uvm_reg_data_t rdata;

    if (rb == null)
      `uvm_fatal("REG_SEQ", "reg_access_seq: rb handle is null!")

    // Write 8'h02 (error_f=1, ready=0) to status_reg
    `uvm_info("REG_SEQ", "Writing 0x02 to status_reg", UVM_MEDIUM)
    rb.status.write(status, 8'h02, UVM_BACKDOOR);
    `uvm_info("REG_SEQ", $sformatf("Write status: %s", status.name()), UVM_MEDIUM)

    // Read back
    rb.status.read(status, rdata, UVM_BACKDOOR);
    `uvm_info("REG_SEQ", $sformatf("Read back: 0x%0h  status: %s",
              rdata, status.name()), UVM_MEDIUM)

    // Check individual fields via mirror
    `uvm_info("REG_SEQ", $sformatf("ready field mirror: %0d",
              rb.status.ready.get_mirrored_value()), UVM_MEDIUM)
    `uvm_info("REG_SEQ", $sformatf("error_f field mirror: %0d",
              rb.status.error_f.get_mirrored_value()), UVM_MEDIUM)
  endtask
endclass

// ============================================================
// Test
// ============================================================
class ch20_test extends uvm_test;
  `uvm_component_utils(ch20_test)

  my_reg_block rb;

  function new(string name = "ch20_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Debug Fix: was "reg_block rb; rb.build();"
    // Fixed: allocate first, then call build()
    rb = my_reg_block::type_id::create("rb");   // Fixed: create() before build()
    rb.build();                                  // Fixed: calls lock_model() internally
    `uvm_info(get_name(), "Register block built successfully", UVM_MEDIUM)
  endfunction

  task run_phase(uvm_phase phase);
    reg_access_seq seq;
    phase.raise_objection(this);

    seq    = reg_access_seq::type_id::create("seq");
    seq.rb = rb;
    seq.start(null);

    phase.drop_objection(this);
  endtask
endclass

module ch20_top;
  initial run_test("ch20_test");
endmodule
