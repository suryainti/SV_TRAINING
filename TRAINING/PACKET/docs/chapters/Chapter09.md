---
marp: true
theme: default
paginate: true
---

# **Chapter 09 — UVM Basics**

---

# **UVM = Universal Verification Methodology**
- Standardized  
- Reusable  
- Scalable  
- Class‑based  

---

# **UVM Components**
- Sequence item  
- Sequence  
- Sequencer  
- Driver  
- Monitor  
- Agent  
- Environment  
- Test  

---

# **Factory Example**

`systemverilog
pkt = pkt::type_id::create("pkt");
