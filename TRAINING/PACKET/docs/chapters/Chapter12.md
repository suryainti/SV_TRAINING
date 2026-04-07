---
marp: true
theme: default
paginate: true
---

# **Chapter 12 — UVM Driver & Sequencer**

---

# **Driver Responsibilities**
- Get items from sequencer  
- Drive DUT interface  
- Convert transaction → pin wiggles  

---

# **Driver Example**

`systemverilog
task run_phase(uvm_phase phase);
  seq_item_port.get_next_item(req);
  drive(req);
  seq_item_port.item_done();
endtask
