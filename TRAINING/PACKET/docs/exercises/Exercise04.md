---
marp: true
theme: default
paginate: true
---

# **Exercise 04 — SystemVerilog OOP**

---

## **Conceptual Questions**
1. What is inheritance?
2. What is polymorphism?
3. Why are classes useful in verification?

---

## **Coding Tasks**
### **Task 1**
Create a base class packet_base with:
- and bit[7:0] addr
- unction display()

### **Task 2**
Extend it into packet_ext with:
- and bit[7:0] crc

---

## **Debug Challenge**
Fix the following:

`systemverilog
class A;
  int x;
class B extends A;
  int y;
endclass
