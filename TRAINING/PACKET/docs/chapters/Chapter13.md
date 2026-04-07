---
marp: true
theme: default
paginate: true
---

# **Chapter 13 — UVM Monitor & Analysis Ports**

---

# **Monitor Responsibilities**
- Passive component  
- Observes DUT signals  
- Converts pin wiggles → transactions  
- Sends transactions via analysis port  

---

# **Analysis Port Example**

`systemverilog
uvm_analysis_port #(pkt) ap;

ap.write(pkt);
