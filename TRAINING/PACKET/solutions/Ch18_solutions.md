# Chapter 18 — UVM TLM : Solutions

## Conceptual Questions

### Q1: What is TLM and why is it used?
**Answer:** **Transaction Level Modelling (TLM)** is an abstraction methodology where communication between components is modelled as method calls on abstract transactions rather than signal-level waveforms. In UVM, TLM provides standardised port/export/imp interfaces (put, get, peek, analysis) that decouple components from each other — a producer only knows it has a "put port" and a consumer only knows it has a "put export," with the actual connection made externally in `connect_phase`. This decoupling enables independent development, testing, and reuse of components.

### Q2: What is the difference between analysis ports and TLM FIFOs?
**Answer:** An **analysis port** (`uvm_analysis_port`) is a non-blocking, one-to-many broadcast — `write()` returns immediately and delivers to all subscribers simultaneously; the sender cannot be stalled. A **TLM FIFO** (`uvm_tlm_analysis_fifo` or `uvm_tlm_fifo`) is a buffered channel — `put()` blocks if the FIFO is full and `get()` blocks if it is empty. Analysis ports are used for monitoring (fire-and-forget broadcast); TLM FIFOs are used for producer-consumer synchronisation where flow control (backpressure) is needed.

### Q3: When should you use blocking vs non-blocking TLM calls?
**Answer:** Use **blocking** calls (`put`, `get`) when the component should wait until the transaction is accepted or available — for example, a driver waiting for the next sequence item. Use **non-blocking** calls (`try_put`, `try_get`, `can_put`, `can_get`) when the component should continue working if no transaction is available rather than stalling — for example, a monitor trying to flush buffered data without blocking the sampling loop. Non-blocking calls are also used in zero-time contexts (functions) where tasks (which can block) are not allowed.

---

## Coding Tasks

### Task 1
Create a TLM FIFO, write a packet into it, read a packet from it.

```systemverilog
class tlm_demo extends uvm_component;
  `uvm_component_utils(tlm_demo)

  uvm_tlm_fifo #(my_pkt) fifo;

  function new(string name = "tlm_demo", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fifo = new("fifo", this);
  endfunction

  task run_phase(uvm_phase phase);
    my_pkt wr_pkt, rd_pkt;
    phase.raise_objection(this);

    // Write (put) a packet
    wr_pkt = my_pkt::type_id::create("wr_pkt");
    wr_pkt.addr = 8'hAB; wr_pkt.data = 8'hCD;
    fifo.put(wr_pkt);
    `uvm_info("TLM", $sformatf("Put: %s", wr_pkt.convert2string()), UVM_MEDIUM)

    // Read (get) the packet
    fifo.get(rd_pkt);
    `uvm_info("TLM", $sformatf("Got: %s", rd_pkt.convert2string()), UVM_MEDIUM)

    phase.drop_objection(this);
  endtask
endclass
```

### Task 2
Connect a monitor's analysis port to a scoreboard's analysis export.

```systemverilog
// In environment connect_phase:
function void connect_phase(uvm_phase phase);
  // Direct analysis port connection
  mon.ap.connect(sb.analysis_export);

  // Alternatively via analysis FIFO (for buffered scenarios):
  // mon.ap.connect(analysis_fifo.analysis_export);
  // sb_reader.get_port.connect(analysis_fifo.get_export);
endfunction
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
fifo.put = pkt;
```

**Bug:** `put` is a **task** (blocking method) on the TLM FIFO, not a data member variable. Using `=` attempts a field assignment, which is illegal. The correct syntax is a task call.

**Fixed code:**
```systemverilog
fifo.put(pkt);   // Fixed: put() is a task call, not an assignment
```

**Explanation:** `uvm_tlm_fifo#(T)` provides `put(T t)` as a blocking task that waits for space in the FIFO and then stores the transaction. Writing `fifo.put = pkt` is syntactically incorrect — `put` is a method, not a member variable, so it cannot appear on the left side of an assignment. The fix is simply to call it as a task: `fifo.put(pkt)`. This is analogous to the `ap.write(pkt)` fix in Chapter 13.
