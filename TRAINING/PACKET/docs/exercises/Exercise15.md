---
marp: true
theme: default
paginate: true
---

# **Exercise 15 — UVM Environment & Scoreboard**

---

## **Conceptual Questions**
1. What is the purpose of the environment?
2. How does the scoreboard receive transactions?
3. Why is the environment the top‑level container for agents?

---

## **Coding Tasks**
### **Task 1**
Create an environment that:
- Instantiates an agent  
- Instantiates a scoreboard  
- Connects monitor → scoreboard via analysis port  

### **Task 2**
Write a scoreboard that:
- Stores expected packets  
- Compares actual packets  
- Prints mismatches  

---

## **Debug Challenge**
Fix the following:

`systemverilog
mon.ap.connect(sb.exp);
