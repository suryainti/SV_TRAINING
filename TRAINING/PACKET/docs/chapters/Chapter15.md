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

`systemverilog
function void write(pkt p);
  exp_mb.put(p);
endfunction
