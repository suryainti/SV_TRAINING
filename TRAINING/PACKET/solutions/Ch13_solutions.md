# Chapter 13 — UVM Monitor & Analysis Ports : Solutions

## Conceptual Questions

### Q1: Why is a monitor passive?
**Answer:** A monitor **only observes** DUT interface signals — it never drives them. If a monitor drove signals, it would conflict with the driver, corrupt DUT inputs, and invalidate the stimulus. The monitor samples signals at the correct protocol points (typically on a clock edge), reconstructs the abstract transaction from the observed waveform, and publishes it without affecting the DUT. This passivity is what allows the same monitor to be used in both active and passive agent configurations.

### Q2: What is the purpose of an analysis port?
**Answer:** An **analysis port** (`uvm_analysis_port`) is a one-to-many broadcast mechanism. When the monitor calls `ap.write(transaction)`, the write is delivered to all subscribers (scoreboards, coverage collectors, loggers) simultaneously without the monitor knowing who they are. Analysis ports implement the Observer design pattern — the monitor is decoupled from all downstream consumers. Unlike TLM FIFO ports, analysis port writes are non-blocking and cannot cause the monitor to stall.

### Q3: What components typically subscribe to monitor outputs?
**Answer:** The primary subscribers are: (1) **Scoreboards** — which compare observed transactions against expected values; (2) **Functional coverage collectors** — which sample covergroups based on observed transactions; (3) **Loggers** — which record all observed transactions to a file or database; and (4) **Protocol checkers** — which verify that the observed transaction sequence obeys protocol rules. All subscribe via analysis exports connected to the monitor's analysis port.

---

## Coding Tasks

### Task 1
Write a monitor that samples interface signals, builds a packet, and sends it via an analysis port.

```systemverilog
class bus_monitor extends uvm_monitor;
  `uvm_component_utils(bus_monitor)

  uvm_analysis_port #(bus_pkt) ap;

  virtual bus_if vif;

  function new(string name = "bus_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db #(virtual bus_if)::get(this, "", "vif", vif))
      `uvm_fatal("CFG", "Could not get vif from config DB")
  endfunction

  task run_phase(uvm_phase phase);
    bus_pkt pkt;
    forever begin
      @(posedge vif.clk);
      if (vif.valid) begin
        pkt = bus_pkt::type_id::create("pkt");
        pkt.addr = vif.addr;
        pkt.data = vif.data;
        `uvm_info("MON", $sformatf("Observed: %s", pkt.convert2string()), UVM_MEDIUM)
        ap.write(pkt);   // broadcast to all subscribers
      end
    end
  endtask
endclass
```

### Task 2
Create a subscriber that prints every received packet.

```systemverilog
class bus_subscriber extends uvm_subscriber #(bus_pkt);
  `uvm_component_utils(bus_subscriber)

  function new(string name = "bus_subscriber", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Called automatically when monitor calls ap.write()
  function void write(bus_pkt pkt);
    `uvm_info("SUB", $sformatf("Received: %s", pkt.convert2string()), UVM_MEDIUM)
  endfunction
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
ap.write = pkt;
```

**Bug:** `write` is a **method** (function) of the analysis port, not a member variable. Using `=` attempts a field assignment, which is illegal. The correct syntax is a method call with parentheses.

**Fixed code:**
```systemverilog
ap.write(pkt);   // Fixed: write() is a method call, not an assignment
```

**Explanation:** `uvm_analysis_port#(T)` defines `write(T t)` as a virtual function that broadcasts the transaction to all connected subscribers. The method is called using standard function call syntax `ap.write(pkt)`. Writing `ap.write = pkt` is a syntax error because `write` is not a data member — it is a function. This is a common mistake for engineers new to UVM TLM.
