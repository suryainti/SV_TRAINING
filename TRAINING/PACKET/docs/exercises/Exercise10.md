---
marp: true
theme: default
paginate: true
---

# **Exercise 10 — UVM Phases**

---

## **Conceptual Questions**
1. What happens in the build phase?
2. What is the purpose of the connect phase?
3. Why do we use objections in the run phase?

---

## **Coding Tasks**
### **Task 1**
Write a component that prints a message in:
- build_phase  
- connect_phase  
- run_phase  

### **Task 2**
Raise and drop objections in run_phase.

---

## **Debug Challenge**
Fix the following:

`systemverilog
task run_phase();
  phase.raise_objection;
  #10;
  phase.drop_objection;
endtask
