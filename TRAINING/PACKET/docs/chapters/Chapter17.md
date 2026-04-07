---
marp: true
theme: default
paginate: true
---

# **Chapter 17 — UVM Factory & Config DB**

---

# **Factory**
- Type‑based creation  
- Overrides for reuse  
- No hard‑coded 
ew()  

---

# **Factory Example**

`systemverilog
my_drv::type_id::set_type_override(my_drv_ext::get_type());

uvm_config_db#(virtual router_if)::set(this, "*", "vif", vif);
