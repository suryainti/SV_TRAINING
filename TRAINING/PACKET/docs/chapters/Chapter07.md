---
marp: true
theme: default
paginate: true
---

# **Chapter 07 — SystemVerilog Interfaces**

---

# **Why Interfaces?**
- Bundle signals  
- Reduce port clutter  
- Enable modports  
- Clean TB–DUT connectivity  

---

# **Interface Example**

`systemverilog
interface router_if(input bit clk);
  logic valid_in;
  logic [7:0] data_in;
endinterface
modport drv_mp (output valid_in, data_in);
modport mon_mp (input valid_in, data_in);
