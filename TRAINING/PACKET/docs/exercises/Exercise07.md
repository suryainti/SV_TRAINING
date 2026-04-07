---
marp: true
theme: default
paginate: true
---

# **Exercise 07 — SystemVerilog Interfaces**

---

## **Conceptual Questions**
1. Why are interfaces used in verification?
2. What is a modport?
3. How do interfaces reduce port clutter?

---

## **Coding Tasks**
### **Task 1**
Create an interface us_if with:
- logic valid
- logic [7:0] data
- logic ready

### **Task 2**
Add two modports:
- drv_mp (output valid, data; input ready)
- mon_mp (input valid, data, ready)

---

## **Debug Challenge**
Fix the following:

`systemverilog
interface intf(clk);
  logic a;
  modport mp (input a, clk);
endinterface
