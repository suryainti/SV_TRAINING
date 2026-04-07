$chapter11 = @"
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

```systemverilog
class my_seq extends uvm_sequence #(my_item);
  `uvm_object_utils(my_seq)
  task body();
    `uvm_do(req)
  endtask
endclass
"@
Write-File "$root\docs\chapters\Chapter11.md" $chapter11


$chapter12 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 12 — UVM Driver & Sequencer**

---

# **Driver Responsibilities**
- Get items from sequencer  
- Drive DUT interface  
- Convert transaction → pin wiggles  

---

# **Driver Example**

```systemverilog
task run_phase(uvm_phase phase);
  seq_item_port.get_next_item(req);
  drive(req);
  seq_item_port.item_done();
endtask
"@
Write-File "$root\docs\chapters\Chapter12.md" $chapter12

$chapter13 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 13 — UVM Monitor & Analysis Ports**

---

# **Monitor Responsibilities**
- Passive component  
- Observes DUT signals  
- Converts pin wiggles → transactions  
- Sends transactions via analysis port  

---

# **Analysis Port Example**

```systemverilog
uvm_analysis_port #(pkt) ap;

ap.write(pkt);
"@
Write-File "$root\docs\chapters\Chapter13.md" $chapter13

$chapter14 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 14 — UVM Agent Architecture**

---

# **Agent Types**
- Active agent  
- Passive agent  

---

# **Agent Contains**
- Sequencer  
- Driver  
- Monitor  

---

# **Agent Example**

```systemverilog
class my_agent extends uvm_agent;
  my_driver drv;
  my_sequencer seqr;
  my_monitor mon;
endclass
"@
Write-File "$root\docs\chapters\Chapter14.md" $chapter14

$chapter15 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 15 — UVM Environment & Scoreboard**

---

# **Environment Responsibilities**
- Instantiate agents  
- Instantiate scoreboard  
- Connect analysis ports  
- Provide top‑level structure  

---

# **Scoreboard Responsibilities**
- Compare expected vs actual  
- Use mailboxes or TLM  
- Report mismatches  

---

# **Scoreboard Example**

```systemverilog
function void write(pkt p);
  exp_mb.put(p);
endfunction
"@
Write-File "$root\docs\chapters\Chapter15.md" $chapter15

