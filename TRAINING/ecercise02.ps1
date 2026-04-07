$exercise06 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 06 — Advanced Randomization**

---

## **Conceptual Questions**
1. What is the difference between `rand` and `randc`?
2. What is a distribution constraint?
3. When should you use implication constraints?

---

## **Coding Tasks**
### **Task 1**
Create a class with:
- `rand bit[7:0] addr`
- `rand bit[7:0] len`
- Constraint: `addr dist {0 := 20, [1:10] := 80}`

### **Task 2**
Add an implication constraint:
- If `len > 10`, then `addr < 5`

---

## **Debug Challenge**
Fix the following:

```systemverilog
constraint c1 { addr dist {0 = 50, 1 = 50}; }
"@
Write-File "$root\docs\exercises\Exercise06.md" $exercise06


$exercise07 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 07 — SystemVerilog Interfaces**

---

## **Conceptual Questions**
1. Why are interfaces used in verification?
2. What is a modport?
3. How do interfaces reduce port clutter?

---

## **Coding Tasks**
### **Task 1**
Create an interface `bus_if` with:
- `logic valid`
- `logic [7:0] data`
- `logic ready`

### **Task 2**
Add two modports:
- `drv_mp` (output valid, data; input ready)
- `mon_mp` (input valid, data, ready)

---

## **Debug Challenge**
Fix the following:

```systemverilog
interface intf(clk);
  logic a;
  modport mp (input a, clk);
endinterface
"@
Write-File "$root\docs\exercises\Exercise07.md" $exercise07

$exercise08 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 08 — SystemVerilog Assertions (SVA)**

---

## **Conceptual Questions**
1. What is the difference between immediate and concurrent assertions?
2. What is a property?
3. Why are assertions important in verification?

---

## **Coding Tasks**
### **Task 1**
Write a property that checks:
- If `valid` is high, then `ready` must be high on the next cycle.

### **Task 2**
Write an immediate assertion that checks:
- `data != 8'hFF`

---

## **Debug Challenge**
Fix the following:

```systemverilog
assert property @(posedge clk) a |-> b;
"@
Write-File "$root\docs\exercises\Exercise08.md" $exercise08

$exercise09 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 09 — UVM Basics**

---

## **Conceptual Questions**
1. What is the purpose of the UVM factory?
2. What is a sequence item?
3. What is the difference between a driver and a monitor?

---

## **Coding Tasks**
### **Task 1**
Create a simple sequence item with:
- `rand bit[7:0] addr`
- `rand bit[7:0] data`

### **Task 2**
Register it with the factory.

---

## **Debug Challenge**
Fix the following:

```systemverilog
class my_item extends uvm_sequence_item;
  rand bit[7:0] a;
  `uvm_object_utils
endclass
"@
Write-File "$root\docs\exercises\Exercise09.md" $exercise09

$exercise10 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 10 — UVM Phases**

---

## **Conceptual Questions**
1. What happens in the build phase?
2. What is the purpose of the connect phase?
3. Why do we use objections in the run phase?

---

## **Coding Tasks**
### **Task 1**
Write a component that prints a message in:
- build_phase  
- connect_phase  
- run_phase  

### **Task 2**
Raise and drop objections in run_phase.

---

## **Debug Challenge**
Fix the following:

```systemverilog
task run_phase();
  phase.raise_objection;
  #10;
  phase.drop_objection;
endtask
"@
Write-File "$root\docs\exercises\Exercise10.md" $exercise10






