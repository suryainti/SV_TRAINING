# Chapter 12 — UVM Driver & Sequencer : Solutions

## Conceptual Questions

### Q1: What is the role of a driver in UVM?
**Answer:** The **driver** is the component that translates abstract sequence items into physical pin-level activity on the DUT interface. It pulls items from the sequencer one at a time via `seq_item_port.get_next_item()`, extracts the transaction fields (address, data, command), drives those values onto interface signals cycle-by-cycle according to the protocol timing, then calls `seq_item_port.item_done()` to acknowledge completion and allow the sequencer to send the next item. The driver is the only component that directly drives DUT input signals.

### Q2: What is the purpose of seq_item_port?
**Answer:** `seq_item_port` is a TLM (Transaction Level Modelling) pull port on the driver that connects to the sequencer's `seq_item_export`. The driver uses it to request and receive sequence items from the sequencer. The key methods are `get_next_item(req)` — which blocks until an item is available — and `item_done()` — which signals the sequencer that the item has been consumed. This port/export pair decouples the driver from the sequencer, allowing either to be swapped independently.

### Q3: How does a sequencer arbitrate between sequences?
**Answer:** The UVM sequencer maintains a queue of active sequence requests and applies an arbitration policy to decide which sequence gets to send its item next. The default policy is `SEQ_ARB_FIFO` (first-in, first-out by request order). Other policies include `SEQ_ARB_WEIGHTED` (priority-weighted random), `SEQ_ARB_RANDOM`, `SEQ_ARB_STRICT_FIFO`, and `SEQ_ARB_USER` (custom). A sequence calls `start_item()` to request arbitration and blocks until granted, then calls `finish_item()` to complete the transaction handshake with the driver.

---

## Coding Tasks

### Task 1
Write a driver that gets a sequence item, calls a `drive()` task, and completes the item.

```systemverilog
class bus_seq_item extends uvm_sequence_item;
  `uvm_object_utils(bus_seq_item)
  rand bit [7:0] addr;
  rand bit [7:0] data;
  function new(string name = "bus_seq_item"); super.new(name); endfunction
endclass

class bus_driver extends uvm_driver #(bus_seq_item);
  `uvm_component_utils(bus_driver)

  function new(string name = "bus_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    bus_seq_item req;
    forever begin
      seq_item_port.get_next_item(req);
      drive(req);
      seq_item_port.item_done();
    end
  endtask

  task drive(bus_seq_item item);
    `uvm_info("DRV", $sformatf("Driving addr=0x%0h data=0x%0h",
              item.addr, item.data), UVM_MEDIUM)
    #10; // Simulate protocol timing
  endtask
endclass
```

### Task 2
Write a sequencer class and register it with the factory.

```systemverilog
class bus_sequencer extends uvm_sequencer #(bus_seq_item);
  `uvm_component_utils(bus_sequencer)

  function new(string name = "bus_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
task run_phase(phase);
  seq_item_port.get(req);
  drive(req);
  seq_item_port.done();
endtask
```

**Bug:** Three errors: (1) `run_phase` is missing the `uvm_phase` type on its argument. (2) The correct method to get an item is `get_next_item(req)`, not `get(req)`. (3) The method to signal item completion is `item_done()`, not `done()`.

**Fixed code:**
```systemverilog
task run_phase(uvm_phase phase);          // Fixed: added uvm_phase type
  seq_item_port.get_next_item(req);      // Fixed: get -> get_next_item
  drive(req);
  seq_item_port.item_done();             // Fixed: done() -> item_done()
endtask
```

**Explanation:** `uvm_phase phase` is the mandatory argument for all UVM phase tasks. `get()` is not a method on `uvm_sqr_if` — the correct blocking get method is `get_next_item()`. `done()` does not exist; the sequencer acknowledgement method is `item_done()`. These are defined in `uvm_driver` base class and follow the UVM TLM pull protocol.
