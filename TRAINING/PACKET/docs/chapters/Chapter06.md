---
marp: true
theme: default
paginate: true
---

# **Chapter 06 — Advanced Randomization**

---

# **rand vs randc**
- and → random each time  
- andc → cycles through all values before repeating  

---

# **Constraint Types**
- Hard constraints  
- Soft constraints  
- Implication constraints  
- Distribution constraints  

---

# **Distribution Example**

`systemverilog
constraint c_dist {
  addr dist { 0 := 40, [1:10] := 60 };
}
constraint c_imp {
  (mode == 1) -> (len inside {[4:8]});
}
