$exercise16 = @"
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
Add a message in `build_phase` and `run_phase`.

---

## **Debug Challenge**
Fix the following:

```systemverilog
class my_test extends uvm_test;
  env e;
  function build_phase(phase);
    e = env::type_id::create("e");
  endfunction
endclass
"@
Write-File "$root\docs\exercises\Exercise16.md" $exercise16


$exercise17 = @"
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
- `router_driver` → `router_driver_cov`

### **Task 2**
Use config DB to:
- Set a virtual interface  
- Retrieve it inside the driver  

---

## **Debug Challenge**
Fix the following:

```systemverilog
uvm_config_db#(int)::set("*", this, "val", 5);
"@
Write-File "$root\docs\exercises\Exercise17.md" $exercise17


$exercise18 = @"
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

```systemverilog
fifo.put = pkt;
"@
Write-File "$root\docs\exercises\Exercise18.md" $exercise18

$exercise19 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 19 — UVM Reporting & Objections**

---

## **Conceptual Questions**
1. What is the purpose of UVM reporting macros?
2. Why do we use objections in run_phase?
3. What happens if objections are not dropped?

---

## **Coding Tasks**
### **Task 1**
Write a component that prints:
- `uvm_info`  
- `uvm_warning`  
- `uvm_error`  

### **Task 2**
Raise an objection, wait 20 cycles, then drop it.

---

## **Debug Challenge**
Fix the following:

```systemverilog
phase.raise_objection;
#10;
phase.drop_objection;
"@
Write-File "$root\docs\exercises\Exercise19.md" $exercise19


$exercise20 = @"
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
- Name: `status_reg`
- Fields: `ready` (1 bit), `error` (1 bit)

### **Task 2**
Write a sequence that:
- Writes to the register  
- Reads back the value  

---

## **Debug Challenge**
Fix the following:

```systemverilog
reg_block rb;
rb.build();
"@
Write-File "$root\docs\exercises\Exercise20.md" $exercise20


$exercise21 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 21 — Coverage‑Driven Verification**

---

## **Conceptual Questions**
1. What is functional coverage?
2. What is cross coverage?
3. Why is coverage used to guide stimulus?

---

## **Coding Tasks**
### **Task 1**
Create a covergroup with:
- Coverpoint: `addr`
- Coverpoint: `len`
- Cross: `addr x len`

### **Task 2**
Sample the covergroup inside a monitor.

---

## **Debug Challenge**
Fix the following:

```systemverilog
covergroup cg;
  coverpoint a;
endgroup
cg.sample();
"@
Write-File "$root\docs\exercises\Exercise21.md" $exercise21

$exercise22 = @"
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

```systemverilog
run_test("my_test);
"@
Write-File "$root\docs\exercises\Exercise22.md" $exercise22




