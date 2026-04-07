$chapter06 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 06 — Advanced Randomization**

---

# **rand vs randc**
- `rand` → random each time  
- `randc` → cycles through all values before repeating  

---

# **Constraint Types**
- Hard constraints  
- Soft constraints  
- Implication constraints  
- Distribution constraints  

---

# **Distribution Example**

```systemverilog
constraint c_dist {
  addr dist { 0 := 40, [1:10] := 60 };
}
constraint c_imp {
  (mode == 1) -> (len inside {[4:8]});
}
"@
Write-File "$root\docs\chapters\Chapter06.md" $chapter06



$chapter07 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 07 — SystemVerilog Interfaces**

---

# **Why Interfaces?**
- Bundle signals  
- Reduce port clutter  
- Enable modports  
- Clean TB–DUT connectivity  

---

# **Interface Example**

```systemverilog
interface router_if(input bit clk);
  logic valid_in;
  logic [7:0] data_in;
endinterface
modport drv_mp (output valid_in, data_in);
modport mon_mp (input valid_in, data_in);
"@
Write-File "$root\docs\chapters\Chapter07.md" $chapter07



$chapter08 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 08 — SystemVerilog Assertions (SVA)**

---

# **Why Assertions?**
- Catch bugs early  
- Document design intent  
- Improve debug efficiency  

---

# **Immediate Assertions**

```systemverilog
assert (a == b) else $error("Mismatch");
property p_valid;
  @(posedge clk) valid |-> ready;
endproperty

assert property(p_valid);
"@
Write-File "$root\docs\chapters\Chapter08.md" $chapter08



$chapter09 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 09 — UVM Basics**

---

# **UVM = Universal Verification Methodology**
- Standardized  
- Reusable  
- Scalable  
- Class‑based  

---

# **UVM Components**
- Sequence item  
- Sequence  
- Sequencer  
- Driver  
- Monitor  
- Agent  
- Environment  
- Test  

---

# **Factory Example**

```systemverilog
pkt = pkt::type_id::create("pkt");
"@
Write-File "$root\docs\chapters\Chapter09.md" $chapter09

$chapter10 = @"
---
marp: true
theme: default
paginate: true
---

# **Chapter 10 — UVM Phases**

---

# **Build Phase**
- Construct components  
- Configure objects  

---

# **Connect Phase**
- Connect TLM ports  
- Hook up analysis ports  

---

# **Run Phase**
- Main simulation  
- Raise/drop objections  

---

# **Phase Example**

```systemverilog
task run_phase(uvm_phase phase);
  phase.raise_objection(this);
  ...
  phase.drop_objection(this);
endtask
"@
Write-File "$root\docs\chapters\Chapter10.md" $chapter10


