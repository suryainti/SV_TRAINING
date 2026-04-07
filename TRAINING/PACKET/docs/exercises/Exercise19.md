---
marp: true
theme: default
paginate: true
---

# **Exercise 19 — UVM Reporting & Objections**

---

## **Conceptual Questions**
1. What is the purpose of UVM reporting macros?
2. Why do we use objections in run_phase?
3. What happens if objections are not dropped?

---

## **Coding Tasks**
### **Task 1**
Write a component that prints:
- uvm_info  
- uvm_warning  
- uvm_error  

### **Task 2**
Raise an objection, wait 20 cycles, then drop it.

---

## **Debug Challenge**
Fix the following:

`systemverilog
phase.raise_objection;
#10;
phase.drop_objection;
