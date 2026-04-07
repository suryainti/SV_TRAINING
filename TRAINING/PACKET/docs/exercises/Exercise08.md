---
marp: true
theme: default
paginate: true
---

# **Exercise 08 — SystemVerilog Assertions (SVA)**

---

## **Conceptual Questions**
1. What is the difference between immediate and concurrent assertions?
2. What is a property?
3. Why are assertions important in verification?

---

## **Coding Tasks**
### **Task 1**
Write a property that checks:
- If alid is high, then eady must be high on the next cycle.

### **Task 2**
Write an immediate assertion that checks:
- data != 8'hFF

---

## **Debug Challenge**
Fix the following:

`systemverilog
assert property @(posedge clk) a |-> b;
