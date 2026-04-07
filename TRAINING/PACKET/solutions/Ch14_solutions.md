# Chapter 14 — UVM Agent Architecture : Solutions

## Conceptual Questions

### Q1: What is the difference between an active and passive agent?
**Answer:** An **active agent** contains a driver, sequencer, and monitor — it both generates stimulus (via the driver/sequencer) and observes responses (via the monitor). It is used on the DUT's input-side interfaces. A **passive agent** contains only a monitor — it observes and records transactions but does not drive any signals. It is used on DUT output interfaces or when monitoring a bus that is driven by a real external master. The `is_active` configuration field (type `uvm_active_passive_enum`) controls which mode an agent operates in.

### Q2: What components make up an agent?
**Answer:** An agent contains: (1) a **monitor** (always present, passive observation); (2) a **driver** (active only, drives DUT inputs); and (3) a **sequencer** (active only, arbitrates between sequences and feeds items to the driver). The driver's `seq_item_port` must be connected to the sequencer's `seq_item_export` in the agent's `connect_phase`. The monitor's analysis port is exposed externally so the environment can connect it to scoreboards and coverage collectors.

### Q3: Why is the agent a key unit of reuse?
**Answer:** The agent encapsulates everything needed to drive and monitor one specific interface protocol. By packaging the driver, sequencer, and monitor together with a consistent interface (the analysis port output and the configuration object), the entire agent can be dropped into any environment that uses the same protocol without modification. A UART agent, for example, can be reused across 100 different projects without changes — only the DUT connections and sequences change. This is the primary reuse mechanism in UVM-based verification.

---

## Coding Tasks

### Task 1
Create an agent with driver, sequencer, and monitor.

```systemverilog
class my_agent extends uvm_agent;
  `uvm_component_utils(my_agent)

  my_driver                  drv;
  uvm_sequencer #(my_item)   seqr;
  my_monitor                 mon;

  uvm_analysis_port #(my_item) ap;  // forwarded from monitor

  function new(string name = "my_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon  = my_monitor::type_id::create("mon", this);
    if (get_is_active() == UVM_ACTIVE) begin
      seqr = uvm_sequencer #(my_item)::type_id::create("seqr", this);
      drv  = my_driver::type_id::create("drv",  this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    ap = mon.ap;  // expose monitor port upward
    if (get_is_active() == UVM_ACTIVE)
      drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction
endclass
```

### Task 2
Add `is_active` configuration and conditionally build driver+sequencer.

```systemverilog
// is_active is inherited from uvm_agent as get_is_active()
// Set it in build_phase before calling super.build_phase:

function void build_phase(uvm_phase phase);
  uvm_active_passive_enum is_active_cfg = UVM_ACTIVE;
  void'(uvm_config_db #(uvm_active_passive_enum)::get(
        this, "", "is_active", is_active_cfg));
  set_is_active(is_active_cfg);
  super.build_phase(phase);

  mon  = my_monitor::type_id::create("mon", this);
  if (get_is_active() == UVM_ACTIVE) begin
    seqr = uvm_sequencer #(my_item)::type_id::create("seqr", this);
    drv  = my_driver::type_id::create("drv",  this);
  end
endfunction
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
if(is_active)
  drv = driver::type_id::create("drv");
  seqr = sequencer::type_id::create("seqr");
```

**Bug:** Without a `begin`/`end` block, the `if` statement only applies to the immediately following single line (`drv = ...`). The `seqr` creation line executes unconditionally, which means the sequencer is always instantiated even in passive mode, and the driver is only conditionally created — creating a mismatch.

**Fixed code:**
```systemverilog
if (get_is_active() == UVM_ACTIVE) begin   // Fixed: begin/end block
  drv  = driver::type_id::create("drv",   this);
  seqr = sequencer::type_id::create("seqr", this);
end                                         // both lines now conditional
```

**Explanation:** In SystemVerilog, an `if` without `begin`/`end` only guards the next single statement. Wrapping both `create()` calls in a `begin`/`end` block ensures both the driver and sequencer are created together only when the agent is in active mode. The check was also corrected to use `get_is_active() == UVM_ACTIVE` (the proper UVM API) rather than the bare `is_active` name.
