---
marp: true
theme: default
paginate: true
---

# **Exercise 13 — UVM Monitor & Analysis Ports**

---

## **Conceptual Questions**
1. Why is a monitor passive?
2. What is the purpose of an analysis port?
3. What components typically subscribe to monitor outputs?

---

## **Coding Tasks**
### **Task 1**
Write a monitor that:
- Samples interface signals  
- Builds a packet  
- Sends it via an analysis port  

### **Task 2**
Create a subscriber that prints every received packet.

---

## **Debug Challenge**
Fix the following:

`systemverilog
ap.write = pkt;
