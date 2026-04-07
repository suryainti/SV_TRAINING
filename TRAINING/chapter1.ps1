$chapter01 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 01 — Introduction to SystemVerilog**
### Training Program — PACKET Router Verification

---

# **What is SystemVerilog?**
- Hardware Description + Verification Language  
- Extends Verilog with OOP, constraints, randomization  
- Industry standard for verification  
- Foundation for UVM  

---

# **Why SystemVerilog?**
- Strong typing  
- Classes & OOP  
- Constrained random  
- Functional coverage  
- Assertions  
- Interfaces & modports  

---

# **SV = Three Pillars**
1. **Design constructs**  
2. **Verification constructs**  
3. **Assertions (SVA)**  

---

# **SV in Verification**
- Transaction-level modeling  
- Random stimulus  
- Coverage-driven verification  
- Reusable components  
- UVM built on SystemVerilog  

---

# **Example: Simple Class**

```systemverilog
class pkt;
  rand bit [7:0] addr;
  rand bit [7:0] data;
endclass
"@ 
Write-File "$root\docs\chapters\Chapter01.md" $chapter01