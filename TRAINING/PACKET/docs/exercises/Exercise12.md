---
marp: true
theme: default
paginate: true
---

# **Exercise 12 — UVM Driver & Sequencer**

---

## **Conceptual Questions**
1. What is the role of a driver in UVM?
2. What is the purpose of seq_item_port?
3. How does a sequencer arbitrate between sequences?

---

## **Coding Tasks**
### **Task 1**
Write a driver that:
- Gets a sequence item  
- Calls a drive() task  
- Completes the item  

### **Task 2**
Write a sequencer class and register it with the factory.

---

## **Debug Challenge**
Fix the following:

`systemverilog
task run_phase(phase);
  seq_item_port.get(req);
  drive(req);
  seq_item_port.done();
endtask
