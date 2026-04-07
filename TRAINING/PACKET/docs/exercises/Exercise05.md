---
marp: true
theme: default
paginate: true
---

# **Exercise 05 — Randomization Basics**

---

## **Conceptual Questions**
1. What is the difference between and and andc?
2. What is a constraint block?
3. What happens if randomization fails?

---

## **Coding Tasks**
### **Task 1**
Create a class with:
- and bit[7:0] len
- Constraint: len inside {[1:32]}

### **Task 2**
Randomize the object 10 times and print values.

---

## **Debug Challenge**
Fix the following:

`systemverilog
constraint c1 { len = [1:10]; }
