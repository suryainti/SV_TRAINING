---
marp: true
theme: default
paginate: true
---

# **Exercise 03 — SystemVerilog Data Types**

---

## **Conceptual Questions**
1. What is the difference between packed and unpacked arrays?
2. When should you use a queue?
3. What is the difference between it and logic?

---

## **Coding Tasks**
### **Task 1**
Declare:
- A packed array of 16 bytes  
- A dynamic array of ints  
- A queue of bytes  

### **Task 2**
Write code to push 10 values into the queue.

---

## **Debug Challenge**
Fix the following:

`systemverilog
int q[];
q.push_back(5);
