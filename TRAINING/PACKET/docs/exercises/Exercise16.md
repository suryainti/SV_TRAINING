---
marp: true
theme: default
paginate: true
---

# **Exercise 16 — UVM Test Layer**

---

## **Conceptual Questions**
1. What is the purpose of a UVM test?
2. How does a test configure the environment?
3. Why do we avoid putting stimulus directly inside the test?

---

## **Coding Tasks**
### **Task 1**
Create a test that:
- Instantiates an environment  
- Sets a configuration field  
- Starts a virtual sequence  

### **Task 2**
Add a message in uild_phase and un_phase.

---

## **Debug Challenge**
Fix the following:

`systemverilog
class my_test extends uvm_test;
  env e;
  function build_phase(phase);
    e = env::type_id::create("e");
  endfunction
endclass
