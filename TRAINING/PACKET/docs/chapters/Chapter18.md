---
marp: true
theme: default
paginate: true
---

# **Chapter 18 — UVM TLM**

---

# **What is TLM?**
- Transaction‑Level Modeling  
- Communicate via objects, not pins  

---

# **TLM Types**
- Analysis ports  
- Blocking/non‑blocking put/get  
- FIFOs  

---

# **Analysis Example**

`systemverilog
ap.write(pkt);
