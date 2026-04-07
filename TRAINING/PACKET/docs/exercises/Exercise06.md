---
marp: true
theme: default
paginate: true
---

# **Exercise 06 — Advanced Randomization**

---

## **Conceptual Questions**
1. What is the difference between and and andc?
2. What is a distribution constraint?
3. When should you use implication constraints?

---

## **Coding Tasks**
### **Task 1**
Create a class with:
- and bit[7:0] addr
- and bit[7:0] len
- Constraint: ddr dist {0 := 20, [1:10] := 80}

### **Task 2**
Add an implication constraint:
- If len > 10, then ddr < 5

---

## **Debug Challenge**
Fix the following:

`systemverilog
constraint c1 { addr dist {0 = 50, 1 = 50}; }
