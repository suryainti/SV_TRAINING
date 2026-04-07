---
marp: true
theme: default
paginate: true
---

# **Exercise 02 — Verilog Refresher**

---

## **Conceptual Questions**
1. What is the difference between blocking and non‑blocking assignments?
2. When do you use lways @(*)?
3. What is the purpose of a module?

---

## **Coding Tasks**
### **Task 1**
Write a Verilog module for a 4‑bit AND gate.

### **Task 2**
Add a testbench to toggle inputs.

---

## **Debug Challenge**
Fix the following:

`erilog
always (posedge clk)
  a = b;
