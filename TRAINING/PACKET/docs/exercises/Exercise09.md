---
marp: true
theme: default
paginate: true
---

# **Exercise 09 — UVM Basics**

---

## **Conceptual Questions**
1. What is the purpose of the UVM factory?
2. What is a sequence item?
3. What is the difference between a driver and a monitor?

---

## **Coding Tasks**
### **Task 1**
Create a simple sequence item with:
- and bit[7:0] addr
- and bit[7:0] data

### **Task 2**
Register it with the factory.

---

## **Debug Challenge**
Fix the following:

`systemverilog
class my_item extends uvm_sequence_item;
  rand bit[7:0] a;
  uvm_object_utils
endclass
