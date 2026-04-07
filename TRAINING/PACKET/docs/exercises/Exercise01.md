---
marp: true
theme: default
paginate: true
---

# **Exercise 01 — Introduction to SystemVerilog**

---

## **Conceptual Questions**
1. What are the three pillars of SystemVerilog?
2. Why is SystemVerilog preferred over Verilog for verification?
3. Explain the difference between design constructs and verification constructs.

---

## **Coding Tasks**
### **Task 1**
Write a simple SystemVerilog class with two random variables.

### **Task 2**
Add a function inside the class to print the values.

---

## **Debug Challenge**
Fix the following code:

`systemverilog
class pkt;
  rand bit[7:0] addr
  rand bit[7:0] data;
endclass
