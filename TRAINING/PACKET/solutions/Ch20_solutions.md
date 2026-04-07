# Chapter 20 — UVM Register Model (RGM) : Solutions

## Conceptual Questions

### Q1: What is the purpose of the UVM register model?
**Answer:** The UVM Register Model (RGM / RAL — Register Abstraction Layer) provides an abstract, object-oriented representation of a DUT's register space. Instead of manually constructing bus transactions to read/write registers, testbench code calls high-level methods like `reg.write(status, value)` or `reg.read(status, value)`. The register model automatically handles address mapping, field packing/unpacking, and access-type policies (read-only, write-only, clear-on-read, etc.). It also maintains a **mirror** (what the model thinks the DUT contains) and a **desired** value, enabling automated coverage and self-checking without per-register testbench code.

### Q2: What is a predictor?
**Answer:** A **predictor** (`uvm_reg_predictor`) is a component that listens on an analysis port connected to the bus monitor. Whenever the monitor observes a register access on the bus, the predictor translates it back into a register model operation and updates the model's mirror value to match what was actually driven on the bus. This keeps the register model's internal state synchronised with the DUT's actual register state, enabling the scoreboard to compare observed values against model-predicted values correctly.

### Q3: Why do we need adapters?
**Answer:** An **adapter** (`uvm_reg_adapter`) translates between the abstract register model's generic `uvm_reg_bus_op` structure and the protocol-specific sequence item used by the actual bus agent. For example, an APB adapter converts `{addr, data, kind}` from the RAL into an `apb_seq_item` that the APB driver understands. Without the adapter, the generic register model sequences could not communicate with any specific protocol driver — the adapter is the protocol-specific "glue layer" that makes the RAL portable across different bus protocols.

---

## Coding Tasks

### Task 1
Create a register `status_reg` with fields `ready` (1 bit) and `error` (1 bit).

```systemverilog
class status_reg extends uvm_reg;
  `uvm_object_utils(status_reg)

  uvm_reg_field ready;
  uvm_reg_field error_f;  // 'error' is a keyword in some tools, use error_f

  function new(string name = "status_reg");
    super.new(name, 8, UVM_NO_COVERAGE);  // 8-bit register
  endfunction

  virtual function void build();
    ready   = uvm_reg_field::type_id::create("ready");
    error_f = uvm_reg_field::type_id::create("error_f");

    // configure(parent_reg, size, lsb_pos, access, volatile, reset, has_reset, is_rand, individually_accessible)
    ready.configure(this, 1, 0, "RO", 1, 1'b0, 1, 0, 0);  // bit[0]: read-only
    error_f.configure(this, 1, 1, "RW", 1, 1'b0, 1, 0, 0); // bit[1]: read-write
  endfunction
endclass

// Register block containing status_reg
class my_reg_block extends uvm_reg_block;
  `uvm_object_utils(my_reg_block)

  status_reg status;

  function new(string name = "my_reg_block");
    super.new(name, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();
    default_map = create_map("default_map", 0, 1, UVM_LITTLE_ENDIAN);
    status = status_reg::type_id::create("status");
    status.build();
    status.configure(this, null, "");
    default_map.add_reg(status, 'h00, "RW");
    lock_model();
  endfunction
endclass
```

### Task 2
Write a sequence that writes to the register and reads back the value.

```systemverilog
class reg_access_seq extends uvm_reg_sequence;
  `uvm_object_utils(reg_access_seq)

  my_reg_block rb;

  function new(string name = "reg_access_seq");
    super.new(name);
  endfunction

  task body();
    uvm_status_e status;
    uvm_reg_data_t rdata;

    // Write value to status_reg
    rb.status.write(status, 8'h02, UVM_FRONTDOOR);
    `uvm_info("REG_SEQ", $sformatf("Write status: %s", status.name()), UVM_MEDIUM)

    // Read back
    rb.status.read(status, rdata, UVM_FRONTDOOR);
    `uvm_info("REG_SEQ", $sformatf("Read back: 0x%0h  status: %s",
              rdata, status.name()), UVM_MEDIUM)
  endtask
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
reg_block rb;
rb.build();
```

**Bug:** Two errors: (1) `rb` is never allocated — it is a null handle. You must call `rb = reg_block::type_id::create("rb")` before calling any method on it. (2) `uvm_reg_block::build()` is a virtual function that you override; when building the block externally you call your overridden `build()` which internally calls `lock_model()`. The correct UVM RGM flow is to create the block with `new()` or `type_id::create()`, call its `build()` override, and then optionally set a default map sequencer.

**Fixed code:**
```systemverilog
my_reg_block rb;
rb = my_reg_block::type_id::create("rb");  // Fixed: allocate with create()
rb.build();                                 // Fixed: calls overridden build() + lock_model()
```

**Explanation:** `reg_block rb` declares a handle but does not allocate memory. Calling `rb.build()` on a null handle causes a null dereference at runtime. The factory `type_id::create()` allocates the object and registers it. The `build()` call (your overridden version) then constructs the registers, fields, and maps, and `lock_model()` at the end of `build()` finalises the address map so accesses can be made.
