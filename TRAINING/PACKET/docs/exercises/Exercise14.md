---
marp: true
theme: default
paginate: true
---

# **Exercise 14 — UVM Agent Architecture**

---

## **Conceptual Questions**
1. What is the difference between an active and passive agent?
2. What components make up an agent?
3. Why is the agent a key unit of reuse?

---

## **Coding Tasks**
### **Task 1**
Create an agent with:
- Driver  
- Sequencer  
- Monitor  

### **Task 2**
Add a configuration field is_active and use it to:
- Build driver + sequencer only if active  
- Always build monitor  

---

## **Debug Challenge**
Fix the following:

`systemverilog
if(is_active)
  drv = driver::type_id::create("drv");
  seqr = sequencer::type_id::create("seqr");

