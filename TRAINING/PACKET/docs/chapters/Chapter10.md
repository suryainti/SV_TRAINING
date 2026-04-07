---
marp: true
theme: default
paginate: true
---

# **Chapter 10 — UVM Phases**

---

# **Build Phase**
- Construct components  
- Configure objects  

---

# **Connect Phase**
- Connect TLM ports  
- Hook up analysis ports  

---

# **Run Phase**
- Main simulation  
- Raise/drop objections  

---

# **Phase Example**

`systemverilog
task run_phase(uvm_phase phase);
  phase.raise_objection(this);
  ...
  phase.drop_objection(this);
endtask
