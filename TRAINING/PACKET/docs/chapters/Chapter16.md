---
marp: true
theme: default
paginate: true
---

# **Chapter 16 — UVM Test Layer**

---

# **Role of Test**
- Top of UVM hierarchy  
- Instantiates environment  
- Selects sequences  
- Applies configurations  

---

# **Test Example**

`systemverilog
class my_test extends uvm_test;
  my_env env;
  uvm_component_utils(my_test)
endclass
