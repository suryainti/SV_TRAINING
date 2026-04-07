---
marp: true
theme: default
paginate: true
---

# **Exercise 11 — UVM Sequences Deep Dive**

---

## **Conceptual Questions**
1. What is the purpose of a UVM sequence?
2. How does a virtual sequence differ from a regular sequence?
3. Why do sequences run on a sequencer instead of directly on a driver?

---

## **Coding Tasks**
### **Task 1**
Create a sequence outer_smoke_seq that:
- Creates a packet  
- Randomizes it  
- Sends it using start_item / inish_item

### **Task 2**
Create a virtual sequence that:
- Starts outer_smoke_seq  
- Prints a message before and after execution  

---

## **Debug Challenge**
Fix the following:

`systemverilog
class my_seq extends uvm_sequence;
  task body;
    uvm_do(req)
  endtask
endclass
