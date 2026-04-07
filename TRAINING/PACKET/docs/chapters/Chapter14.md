---
marp: true
theme: default
paginate: true
---

# **Chapter 14 — UVM Agent Architecture**

---

# **Agent Types**
- Active agent  
- Passive agent  

---

# **Agent Contains**
- Sequencer  
- Driver  
- Monitor  

---

# **Agent Example**

`systemverilog
class my_agent extends uvm_agent;
  my_driver drv;
  my_sequencer seqr;
  my_monitor mon;
endclass
