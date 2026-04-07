$chapter16 = @"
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

```systemverilog
class my_test extends uvm_test;
  my_env env;
  `uvm_component_utils(my_test)
endclass
"@
Write-File "$root\docs\chapters\Chapter16.md" $chapter16

$chapter17 = @"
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
- No hard‑coded `new()`  

---

# **Factory Example**

```systemverilog
my_drv::type_id::set_type_override(my_drv_ext::get_type());

uvm_config_db#(virtual router_if)::set(this, "*", "vif", vif);
"@
Write-File "$root\docs\chapters\Chapter17.md" $chapter17

$chapter18 = @"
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

```systemverilog
ap.write(pkt);
"@
Write-File "$root\docs\chapters\Chapter18.md" $chapter18

$chapter19 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 19 — UVM Reporting & Objections**

---

# **Reporting Macros**
- `uvm_info`  
- `uvm_warning`  
- `uvm_error`  
- `uvm_fatal`  

---

# **Example**

```systemverilog
`uvm_info("TAG", "Message", UVM_MEDIUM)
"@
Write-File "$root\docs\chapters\Chapter19.md" $chapter19

$chapter20 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 20 — UVM Register Model (RGM)**

---

# **Why RGM?**
- Abstract register access  
- Mirror HW state  
- Automated sequences  

---

# **Key Components**
- `uvm_reg`  
- `uvm_reg_block`  
- Adapters & predictors  

---

# **End of Chapter 20**
"@
Write-File "$root\docs\chapters\Chapter20.md" $chapter20
$chapter21 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 21 — Coverage‑Driven Verification**

---

# **Coverage Types**
- Code coverage  
- Functional coverage  

---

# **Covergroup Example**

```systemverilog
covergroup cg;
  coverpoint addr;
endgroup
"@
Write-File "$root\docs\chapters\Chapter21.md" $chapter21

$chapter22 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 22 — Final Integration & Best Practices**

---

# **Integration Steps**
- Hook up DUT + interface  
- Connect UVM env  
- Run smoke tests  
- Add regressions  

---

# **Best Practices**
- Keep components reusable  
- Use factory & config DB  
- Write assertions early  
- Track coverage vs testplan  

---

# **PACKET Router Flow**
- RTL + Assertions  
- UVM TB  
- Tests & regressions  
- Coverage closure  

---

# **End of Chapter 22**
"@
Write-File "$root\docs\chapters\Chapter22.md" $chapter22


