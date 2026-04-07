$exercise11 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 11 — UVM Sequences Deep Dive**

---

## **Conceptual Questions**
1. What is the purpose of a UVM sequence?
2. How does a virtual sequence differ from a regular sequence?
3. Why do sequences run on a sequencer instead of directly on a driver?

---

## **Coding Tasks**
### **Task 1**
Create a sequence `router_smoke_seq` that:
- Creates a packet  
- Randomizes it  
- Sends it using `start_item` / `finish_item`

### **Task 2**
Create a virtual sequence that:
- Starts `router_smoke_seq`  
- Prints a message before and after execution  

---

## **Debug Challenge**
Fix the following:

```systemverilog
class my_seq extends uvm_sequence;
  task body;
    `uvm_do(req)
  endtask
endclass
"@
Write-File "$root\docs\exercises\Exercise11.md" $exercise11

$exercise12 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 12 — UVM Driver & Sequencer**

---

## **Conceptual Questions**
1. What is the role of a driver in UVM?
2. What is the purpose of `seq_item_port`?
3. How does a sequencer arbitrate between sequences?

---

## **Coding Tasks**
### **Task 1**
Write a driver that:
- Gets a sequence item  
- Calls a `drive()` task  
- Completes the item  

### **Task 2**
Write a sequencer class and register it with the factory.

---

## **Debug Challenge**
Fix the following:

```systemverilog
task run_phase(phase);
  seq_item_port.get(req);
  drive(req);
  seq_item_port.done();
endtask
"@
Write-File "$root\docs\exercises\Exercise12.md" $exercise12

$exercise13 = @"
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

```systemverilog
ap.write = pkt;
"@
Write-File "$root\docs\exercises\Exercise13.md" $exercise13


$exercise14 = @"
---
marp: true
theme: default
paginate: true
---

# **Exercise 14 — UVM Agent Architecture**

---

## **Conceptual Questions**
1. What is the difference between an active and passive agent?
2. What components make up an agent?
3. Why is the agent a key unit of reuse?

---

## **Coding Tasks**
### **Task 1**
Create an agent with:
- Driver  
- Sequencer  
- Monitor  

### **Task 2**
Add a configuration field `is_active` and use it to:
- Build driver + sequencer only if active  
- Always build monitor  

---

## **Debug Challenge**
Fix the following:

```systemverilog
if(is_active)
  drv = driver::type_id::create("drv");
  seqr = sequencer::type_id::create("seqr");

"@
Write-File "$root\docs\exercises\Exercise14.md" $exercise14


$exercise15 = @"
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

```systemverilog
mon.ap.connect(sb.exp);
"@
Write-File "$root\docs\exercises\Exercise15.md" $exercise15


