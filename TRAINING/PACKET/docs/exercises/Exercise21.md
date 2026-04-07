---
marp: true
theme: default
paginate: true
---

# **Exercise 21 — Coverage‑Driven Verification**

---

## **Conceptual Questions**
1. What is functional coverage?
2. What is cross coverage?
3. Why is coverage used to guide stimulus?

---

## **Coding Tasks**
### **Task 1**
Create a covergroup with:
- Coverpoint: ddr
- Coverpoint: len
- Cross: ddr x len

### **Task 2**
Sample the covergroup inside a monitor.

---

## **Debug Challenge**
Fix the following:

`systemverilog
covergroup cg;
  coverpoint a;
endgroup
cg.sample();
