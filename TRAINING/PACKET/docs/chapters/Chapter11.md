---
marp: true
theme: default
paginate: true
---

# **Chapter 11 — UVM Sequences Deep Dive**

---

# **What is a Sequence?**
- Generates transactions  
- Controls stimulus  
- Runs on a sequencer  
- Can be layered or virtual  

---

# **Sequence Structure**

`systemverilog
class my_seq extends uvm_sequence #(my_item);
  uvm_object_utils(my_seq)
  task body();
    uvm_do(req)
  endtask
endclass
