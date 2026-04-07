---
marp: true
theme: default
paginate: true
---

# **Exercise 22 — Final Integration & Best Practices**

---

## **Conceptual Questions**
1. What are the key steps in integrating a UVM testbench?
2. Why is modularity important in UVM?
3. What are the best practices for coverage closure?

---

## **Coding Tasks**
### **Task 1**
Write a top‑level integration checklist:
- Interface hookup  
- Env instantiation  
- Virtual interface config  
- Test selection  
- Regression setup  

### **Task 2**
Write a smoke test that:
- Runs a basic sequence  
- Prints pass/fail  

---

## **Debug Challenge**
Fix the following:

`systemverilog
run_test("my_test);
