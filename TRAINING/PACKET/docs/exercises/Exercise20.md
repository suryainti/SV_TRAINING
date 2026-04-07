---
marp: true
theme: default
paginate: true
---

# **Exercise 20 — UVM Register Model (RGM)**

---

## **Conceptual Questions**
1. What is the purpose of the UVM register model?
2. What is a predictor?
3. Why do we need adapters?

---

## **Coding Tasks**
### **Task 1**
Create a simple register:
- Name: status_reg
- Fields: eady (1 bit), error (1 bit)

### **Task 2**
Write a sequence that:
- Writes to the register  
- Reads back the value  

---

## **Debug Challenge**
Fix the following:

`systemverilog
reg_block rb;
rb.build();
