---
marp: true
theme: default
paginate: true
---

# **Exercise 17 — UVM Factory & Config DB**

---

## **Conceptual Questions**
1. What is the purpose of the UVM factory?
2. What is the difference between type override and instance override?
3. Why is the config DB preferred over global variables?

---

## **Coding Tasks**
### **Task 1**
Use the factory to override:
- outer_driver → outer_driver_cov

### **Task 2**
Use config DB to:
- Set a virtual interface  
- Retrieve it inside the driver  

---

## **Debug Challenge**
Fix the following:

`systemverilog
uvm_config_db#(int)::set("*", this, "val", 5);
