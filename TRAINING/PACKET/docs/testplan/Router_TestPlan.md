---
marp: true
theme: default
paginate: true
---

# **PACKET Router Verification Testplan**
### SystemVerilog + UVM Environment  
### Author: Surya

---

# **1. DUT Overview**

## **1.1 Functional Description**
The PACKET Router accepts incoming packets and routes them to one of multiple output ports based on:
- Header fields  
- Address decoding  
- Routing rules  

It supports:
- Variable packet lengths  
- Backpressure  
- Error detection  
- Reset behavior  

---

## **1.2 DUT Interfaces**
- **Input Interface**
  - alid_in
  - data_in[7:0]
  - eady_in

- **Output Interfaces**
  - alid_out[N]
  - data_out[N][7:0]
  - eady_out[N]

- **Control Signals**
  - clk
  - esetn

---

# **2. Features to Verify**

## **2.1 Basic Functionality**
- Packet acceptance  
- Packet forwarding  
- Correct output port selection  
- Packet length handling  

---

## **2.2 Error Handling**
- CRC error detection  
- Invalid header  
- Length mismatch  
- Overflow / underflow  

---

## **2.3 Backpressure**
- DUT stalls when eady_out is low  
- DUT resumes correctly  
- No packet corruption during stall  

---

## **2.4 Reset Behavior**
- Reset during idle  
- Reset during active packet  
- Reset during backpressure  

---

# **3. Test Scenarios**

## **3.1 Smoke Tests**
- Single packet, valid header  
- Smallest and largest packet sizes  
- One packet per output port  

---

## **3.2 Directed Tests**
- Header boundary values  
- Length boundary values  
- Back‑to‑back packets  
- Packets with same destination  
- Packets with alternating destinations  

---

## **3.3 Random Tests**
- Constrained random packet generation  
- Random lengths  
- Random destinations  
- Random backpressure insertion  

---

## **3.4 Stress Tests**
- Maximum throughput  
- Continuous packets for long duration  
- Random resets during traffic  
- Random ready toggling  

---

## **3.5 Error Injection Tests**
- Corrupted header  
- Corrupted CRC  
- Invalid length  
- Mid‑packet reset  
- Backpressure during error  

---

# **4. Coverage Plan**

## **4.1 Functional Coverage**
### **Coverpoints**
- Destination address  
- Packet length  
- Header fields  
- Error types  
- Backpressure events  

### **Cross Coverage**
- Destination × Length  
- Destination × Backpressure  
- Error type × Packet length  

---

## **4.2 Code Coverage**
- Line  
- Toggle  
- FSM  
- Branch  

Goal: **≥ 95%** for all categories.

---

## **4.3 Assertion Coverage**
- All SVA properties must be triggered  
- No vacuous passes  
- No unreachable properties  

---

# **5. Scoreboard & Checking Strategy**

## **5.1 Scoreboard Responsibilities**
- Maintain expected packet queue  
- Compare expected vs actual  
- Report mismatches  
- Track dropped or duplicated packets  

---

## **5.2 Checking Rules**
- Packet must appear on correct output port  
- Packet data must match input  
- No extra packets  
- No missing packets  
- No corruption during backpressure  

---

# **6. Pass/Fail Criteria**

## **6.1 Pass**
- All tests complete without UVM errors  
- Scoreboard reports zero mismatches  
- All assertions pass  
- Functional coverage ≥ 90%  
- Code coverage ≥ 95%  

## **6.2 Fail**
- Any UVM_FATAL or UVM_ERROR  
- Any assertion failure  
- Scoreboard mismatch  
- Coverage below target  

---

# **7. Regression Strategy**

## **7.1 Daily Smoke Regression**
- 10–20 fast tests  
- Ensures basic functionality  

## **7.2 Nightly Full Regression**
- All directed + random tests  
- Coverage collection enabled  

## **7.3 Weekly Coverage Closure**
- Analyze coverage holes  
- Add new tests or constraints  
- Improve stimulus distribution  

---

# **8. Deliverables**

- UVM Testbench  
- Testplan (this document)  
- Functional coverage model  
- Assertions  
- Regression scripts  
- Final coverage report  
- Sign‑off checklist  

---

# **End of Testplan**
