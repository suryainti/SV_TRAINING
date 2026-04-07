---
marp: true
theme: default
paginate: true
---

# **Chapter 19 — UVM Reporting & Objections**

---

# **Reporting Macros**
- uvm_info  
- uvm_warning  
- uvm_error  
- uvm_fatal  

---

# **Example**

`systemverilog
uvm_info("TAG", "Message", UVM_MEDIUM)
