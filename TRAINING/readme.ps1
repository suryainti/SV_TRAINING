$readme = @"
# **PACKET Router Verification — SystemVerilog + UVM Training Repository**

Welcome to the **PACKET Router Verification Training Repository**, a complete, end‑to‑end learning and project environment designed to teach SystemVerilog, UVM, and real‑world verification methodology through a hands‑on packet router design.

This repo includes:
- 22‑chapter SystemVerilog/UVM slide decks  
- 22 matching exercise files  
- A full UVM testbench  
- SystemVerilog design + interface files  
- A complete verification testplan  
- Automation scripts for generating training materials  

Everything is structured to support both **self‑learning** and **team training**.

---

# **📁 Repository Structure**

---

# **🎯 Purpose of This Repository**

This repo is designed to help you:

### ✔ Learn SystemVerilog from fundamentals to advanced  
### ✔ Understand UVM architecture through real examples  
### ✔ Build a complete verification environment  
### ✔ Practice with exercises and debugging challenges  
### ✔ Follow a professional verification testplan  
### ✔ Run regressions and measure coverage  

It is both a **training course** and a **real verification project**.

---

# **📘 Training Slides (Chapters 1–22)**

All slides are written in **Marp Markdown** and can be exported to:

- PPTX  
- PDF  
- HTML  

Slides cover:

- SystemVerilog basics → advanced  
- OOP, constraints, randomization  
- Interfaces, SVA  
- UVM components  
- UVM phases, factory, config DB  
- TLM, RGM, coverage  
- Best practices and integration  

Slides are located in:
docs/chapters/
---

# **📝 Exercises (1–22)**

Each chapter has a matching exercise file containing:

- Conceptual questions  
- Coding tasks  
- Debugging challenges  
- Mini‑projects  

Exercises are located in:
docs/exercises/

These are Marp‑compatible and can be exported to PDF for students.

---

# **🧪 UVM Testbench**

A complete UVM environment is included:

- Sequence items  
- Sequences + virtual sequences  
- Sequencer  
- Driver  
- Monitor  
- Agent  
- Environment  
- Scoreboard  
- Tests  
- Top module  

This testbench is aligned with the training slides and testplan.

---

# **📑 Verification Testplan**

The full testplan is located at:
docs/testplan/Router_TestPlan.md

It includes:

- DUT overview  
- Features to verify  
- Directed + random + stress tests  
- Error injection  
- Coverage plan  
- Scoreboard strategy  
- Pass/fail criteria  
- Regression strategy  

This is a professional‑grade document suitable for real projects.

---

# **⚙️ Automation Scripts**

PowerShell scripts generate:

- Slide decks  
- Exercise files  
- Directory structure  

These scripts ensure repeatability and eliminate manual work.

---

# **🚀 How to Run Simulations**

1. Navigate to the `tb/` directory  
2. Compile using your simulator (VCS, Questa, Xcelium, etc.)  
3. Run tests using:
run_test("router_smoke_test"); run_test("router_random_test"); run_test("router_stress_test");

4. For regressions, use your regression script or simulator’s batch mode.

---

# **📈 Coverage**

Functional coverage is collected via:

- Covergroups in monitor  
- Cross coverage  
- Error coverage  
- Backpressure coverage  

Code coverage is enabled via simulator flags.

---

# **🏁 Final Notes**

This repository is designed to be:

- Clean  
- Professional  
- Scalable  
- Easy to teach  
- Easy to extend  

It can be used for:

- Corporate training  
- University courses  
- Self‑learning  
- Interview preparation  
- Real verification projects  

Enjoy building, learning, and verifying!

"@
Write-File "$root\README.md" $readme