---
marp: true
theme: default
paginate: true
---

# **Exercise 18 — UVM TLM**

---

## **Conceptual Questions**
1. What is TLM and why is it used?
2. What is the difference between analysis ports and TLM FIFOs?
3. When should you use blocking vs non‑blocking TLM calls?

---

## **Coding Tasks**
### **Task 1**
Create a TLM FIFO and:
- Write a packet into it  
- Read a packet from it  

### **Task 2**
Connect a monitor’s analysis port to a scoreboard’s analysis export.

---

## **Debug Challenge**
Fix the following:

`systemverilog
fifo.put = pkt;
