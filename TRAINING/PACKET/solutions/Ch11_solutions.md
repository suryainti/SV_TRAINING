# Chapter 11 — UVM Sequences Deep Dive : Solutions

## Conceptual Questions

### Q1: What is the purpose of a UVM sequence?
**Answer:** A **UVM sequence** generates a stream of sequence items (transactions) and sends them to a driver through the sequencer. Sequences encapsulate stimulus algorithms — the "what to send and in what order" — completely separated from the "how to drive signals" logic in the driver. This separation enables the same driver to be used with many different sequences, and the same sequence to be reused on different agents, maximising testbench reuse.

### Q2: How does a virtual sequence differ from a regular sequence?
**Answer:** A **regular sequence** runs on a specific sequencer and generates items for one agent/driver. A **virtual sequence** runs on a virtual sequencer (which holds handles to multiple real sequencers) and coordinates stimulus across multiple agents simultaneously — for example, sending AXI transactions on one bus while simultaneously driving APB traffic on another. Virtual sequences provide multi-agent synchronisation from a single, high-level stimulus controller.

### Q3: Why do sequences run on a sequencer instead of directly on a driver?
**Answer:** The **sequencer** provides arbitration between multiple concurrent sequences that may all want to send items to the same driver. Without a sequencer, concurrent sequences would race to drive the interface and corrupt each other's transactions. The sequencer implements priority-based and round-robin arbitration policies, queues requests, and presents items to the driver one at a time in a controlled order. This design also decouples the sequence (what transactions to generate) from the driver (how to drive them), enabling either to be changed independently.

---

## Coding Tasks

### Task 1
Create sequence `router_smoke_seq` that creates a packet, randomizes it, and sends it.

```systemverilog
// Sequence item
class router_pkt extends uvm_sequence_item;
  `uvm_object_utils(router_pkt)
  rand bit [7:0] addr;
  rand bit [7:0] data;

  function new(string name = "router_pkt");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("addr=0x%0h data=0x%0h", addr, data);
  endfunction
endclass

// Smoke sequence
class router_smoke_seq extends uvm_sequence #(router_pkt);
  `uvm_object_utils(router_smoke_seq)

  function new(string name = "router_smoke_seq");
    super.new(name);
  endfunction

  task body();
    router_pkt pkt;
    pkt = router_pkt::type_id::create("pkt");
    start_item(pkt);
    assert(pkt.randomize()) else `uvm_fatal("RAND", "Randomization failed");
    `uvm_info("SMOKE_SEQ", $sformatf("Sending: %s", pkt.convert2string()), UVM_MEDIUM)
    finish_item(pkt);
  endtask
endclass
```

### Task 2
Create a virtual sequence that starts `router_smoke_seq` and prints before/after.

```systemverilog
// Virtual sequencer (holds handles to real sequencers)
class router_vseqr extends uvm_sequencer;
  `uvm_component_utils(router_vseqr)

  uvm_sequencer #(router_pkt) rtr_seqr;

  function new(string name = "router_vseqr", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass

// Virtual sequence
class router_virtual_seq extends uvm_sequence;
  `uvm_object_utils(router_virtual_seq)

  router_vseqr vseqr;

  function new(string name = "router_virtual_seq");
    super.new(name);
  endfunction

  task body();
    router_smoke_seq smoke;
    `uvm_info("VSEQ", "Virtual sequence: BEFORE smoke seq", UVM_MEDIUM)

    smoke = router_smoke_seq::type_id::create("smoke");
    smoke.start(vseqr.rtr_seqr);

    `uvm_info("VSEQ", "Virtual sequence: AFTER smoke seq", UVM_MEDIUM)
  endtask
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
class my_seq extends uvm_sequence;
  task body;
    uvm_do(req)
  endtask
endclass
```

**Bug:** Three errors: (1) `` `uvm_do `` must start with a backtick — it is a macro. (2) `` `uvm_do(req) `` must end with a semicolon. (3) `req` is not declared — `uvm_sequence` has a built-in `req` handle but the class must be parameterised with the item type (`uvm_sequence #(item_type)`) and `req` must be of that type.

**Fixed code:**
```systemverilog
class my_item extends uvm_sequence_item;
  `uvm_object_utils(my_item)
  rand bit [7:0] data;
  function new(string name = "my_item"); super.new(name); endfunction
endclass

class my_seq extends uvm_sequence #(my_item);  // Fixed: parameterised with item type
  `uvm_object_utils(my_seq)

  function new(string name = "my_seq");
    super.new(name);
  endfunction

  task body();
    `uvm_do(req)   // Fixed: backtick added, semicolon added
  endtask
endclass
```

**Explanation:** `` `uvm_do `` is a convenience macro (defined in `uvm_macros.svh`) that internally calls `create_item`, `start_item`, `randomize`, and `finish_item`. It must be prefixed with a backtick. The semicolon after the macro invocation is required because it expands to a statement. The class must also be typed (`uvm_sequence #(my_item)`) so that the built-in `req` handle is correctly typed as `my_item`.
