$exercise01 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 01 — Introduction to SystemVerilog**

---

## **Conceptual Questions**
1. What are the three pillars of SystemVerilog?
2. Why is SystemVerilog preferred over Verilog for verification?
3. Explain the difference between design constructs and verification constructs.

---

## **Coding Tasks**
### **Task 1**
Write a simple SystemVerilog class with two random variables.

### **Task 2**
Add a function inside the class to print the values.

---

## **Debug Challenge**
Fix the following code:

```systemverilog
class pkt;
  rand bit[7:0] addr
  rand bit[7:0] data;
endclass
"@
Write-File "$root\docs\exercises\Exercise01.md" $exercise01


$exercise02 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 02 — Verilog Refresher**

---

## **Conceptual Questions**
1. What is the difference between blocking and non‑blocking assignments?
2. When do you use `always @(*)`?
3. What is the purpose of a module?

---

## **Coding Tasks**
### **Task 1**
Write a Verilog module for a 4‑bit AND gate.

### **Task 2**
Add a testbench to toggle inputs.

---

## **Debug Challenge**
Fix the following:

```verilog
always (posedge clk)
  a = b;
"@
Write-File "$root\docs\exercises\Exercise02.md" $exercise02

$exercise03 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 03 — SystemVerilog Data Types**

---

## **Conceptual Questions**
1. What is the difference between packed and unpacked arrays?
2. When should you use a queue?
3. What is the difference between `bit` and `logic`?

---

## **Coding Tasks**
### **Task 1**
Declare:
- A packed array of 16 bytes  
- A dynamic array of ints  
- A queue of bytes  

### **Task 2**
Write code to push 10 values into the queue.

---

## **Debug Challenge**
Fix the following:

```systemverilog
int q[];
q.push_back(5);
"@
Write-File "$root\docs\exercises\Exercise03.md" $exercise03

$exercise04 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 04 — SystemVerilog OOP**

---

## **Conceptual Questions**
1. What is inheritance?
2. What is polymorphism?
3. Why are classes useful in verification?

---

## **Coding Tasks**
### **Task 1**
Create a base class `packet_base` with:
- `rand bit[7:0] addr`
- `function display()`

### **Task 2**
Extend it into `packet_ext` with:
- `rand bit[7:0] crc`

---

## **Debug Challenge**
Fix the following:

```systemverilog
class A;
  int x;
class B extends A;
  int y;
endclass
"@
Write-File "$root\docs\exercises\Exercise04.md" $exercise04

$exercise05 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 05 — Randomization Basics**

---

## **Conceptual Questions**
1. What is the difference between `rand` and `randc`?
2. What is a constraint block?
3. What happens if randomization fails?

---

## **Coding Tasks**
### **Task 1**
Create a class with:
- `rand bit[7:0] len`
- Constraint: `len inside {[1:32]}`

### **Task 2**
Randomize the object 10 times and print values.

---

## **Debug Challenge**
Fix the following:

```systemverilog
constraint c1 { len = [1:10]; }
"@
Write-File "$root\docs\exercises\Exercise05.md" $exercise05

