# Chapter 21 — Coverage-Driven Verification : Solutions

## Conceptual Questions

### Q1: What is functional coverage?
**Answer:** **Functional coverage** measures which interesting scenarios and corner cases the simulation has actually exercised, based on the design specification. It is user-defined — the engineer writes `covergroup`/`coverpoint` blocks specifying what constitutes "interesting" behaviour (specific addresses, boundary conditions, sequences of events). Unlike code coverage, functional coverage checks whether the *intent* of the design has been tested. When functional coverage reaches 100% of the defined model, verification is considered complete for those features.

### Q2: What is cross coverage?
**Answer:** **Cross coverage** measures the Cartesian product of two or more coverpoints — it tracks which *combinations* of values across multiple variables have been observed. For example, if `addr` has 4 bins and `len` has 3 bins, the cross `addr X len` creates 12 bins, each representing one unique (addr_value, len_value) pair. Cross coverage exposes corner cases that individual coverpoints miss — an address of 0xFF combined with a length of 0 might be perfectly legal individually but illegal together, and only cross coverage will reveal whether that combination was tested.

### Q3: Why is coverage used to guide stimulus?
**Answer:** In coverage-driven verification (CDV), the test generates random stimulus and then consults the coverage database to identify which bins remain un-hit. The test generator biases future stimulus toward uncovered areas — for example, if the cross bin (addr=0, len=MAX) is uncovered, constraints are tightened to generate that exact scenario. This feedback loop between coverage measurement and stimulus generation makes verification efficient and goal-directed, replacing the ad-hoc "run many tests and hope" approach with a systematic, measurable process.

---

## Coding Tasks

### Task 1
Create a covergroup with coverpoint `addr`, coverpoint `len`, and cross `addr x len`.

```systemverilog
class cov_collector;
  bit [7:0] addr;
  bit [7:0] len;

  covergroup pkt_cg;
    cp_addr: coverpoint addr {
      bins zero        = {0};
      bins low         = {[1:63]};
      bins mid         = {[64:127]};
      bins high        = {[128:254]};
      bins max_val     = {255};
    }

    cp_len: coverpoint len {
      bins short_pkt   = {[1:10]};
      bins medium_pkt  = {[11:100]};
      bins long_pkt    = {[101:255]};
      bins zero_len    = {0};
    }

    // Cross: all combinations of addr bucket x len bucket
    ax_addr_len: cross cp_addr, cp_len;
  endgroup

  function new();
    pkt_cg = new();
  endfunction

  function void sample_pkt(bit [7:0] a, bit [7:0] l);
    addr = a;
    len  = l;
    pkt_cg.sample();
  endfunction
endclass
```

### Task 2
Sample the covergroup inside a monitor.

```systemverilog
class cov_monitor extends uvm_monitor;
  `uvm_component_utils(cov_monitor)

  uvm_analysis_port #(my_pkt) ap;
  cov_collector cov;

  function new(string name = "cov_monitor", uvm_component parent = null);
    super.new(name, parent);
    cov = new();  // instantiate the class containing the covergroup
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
  endfunction

  task run_phase(uvm_phase phase);
    my_pkt pkt;
    forever begin
      // Normally: @(posedge vif.clk); sample from interface
      // Here: wait for packet from analysis FIFO (simplified)
      #10;
      pkt = my_pkt::type_id::create("pkt");
      void'(pkt.randomize());

      // Sample coverage with observed values
      cov.sample_pkt(pkt.addr, pkt.data);  // using data as len proxy
      ap.write(pkt);
    end
  endtask
endclass
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
covergroup cg;
  coverpoint a;
endgroup
cg.sample();
```

**Bug:** `cg` is a type name (the covergroup class), not an instance. `cg.sample()` attempts to call `sample()` on a type, which is illegal. You must first create an instance of the covergroup with `new()`, then call `sample()` on the instance handle.

**Fixed code:**
```systemverilog
covergroup cg;
  coverpoint a;
endgroup

cg cg_inst = new();   // Fixed: create an instance of the covergroup
cg_inst.sample();     // Fixed: call sample() on the instance
```

**Explanation:** A `covergroup` definition (like a `class` definition) is a type, not an object. To use it, you must instantiate it with `new()` and store the result in a handle of the covergroup type. The `new()` can be called inline at declaration time (`cg cg_inst = new()`) or separately. Only after instantiation can you call methods like `sample()`, `get_coverage()`, and `start()` on the instance handle `cg_inst`.
