# Chapter 08 — SystemVerilog Assertions (SVA) : Solutions

## Conceptual Questions

### Q1: What is the difference between immediate and concurrent assertions?
**Answer:** An **immediate assertion** is evaluated like a procedural statement at the exact simulation time it is reached — it checks a Boolean expression right now and has no temporal dimension (`assert (expr)`). A **concurrent assertion** uses the `assert property` construct and is evaluated continuously against a sequence of clock edges — it can express temporal behaviour spanning multiple clock cycles (e.g., "A must be high two cycles after B"). Concurrent assertions run in the `Observed` simulation region and are the basis of formal property checking.

### Q2: What is a property?
**Answer:** A **property** is a named temporal specification declared with the `property ... endproperty` construct. It encapsulates a sequence or a combination of sequences with logical operators (`|->`, `|=>`, `and`, `or`, `not`). Properties are the reusable building blocks of concurrent assertions — you declare the property once and can `assert`, `assume`, or `cover` it, enabling the same temporal spec to be used for simulation checking, formal assumptions, and coverage measurement.

### Q3: Why are assertions important in verification?
**Answer:** Assertions catch bugs at the exact point where a protocol violation occurs rather than after the violation causes a downstream failure that is hard to trace. They serve as executable documentation of design intent — if a protocol rule is written as an assertion, it is automatically checked on every relevant clock edge throughout simulation. Coverage properties (`cover`) also drive functional coverage. In formal verification, concurrent assertions become the specification that the formal tool exhaustively proves or disproves.

---

## Coding Tasks

### Task 1
Write a property that checks: if `valid` is high, then `ready` must be high on the next cycle.

```systemverilog
// Property: valid implies ready one cycle later
property p_valid_ready;
  @(posedge clk) valid |-> ##1 ready;
endproperty

// Assertion binding
a_valid_ready: assert property (p_valid_ready)
  else $error("Protocol violation: valid high but ready not high next cycle");
```

### Task 2
Write an immediate assertion that checks `data != 8'hFF`.

```systemverilog
// Immediate assertion (inside a procedural block)
always @(posedge clk) begin
  a_data_not_ff: assert (data !== 8'hFF)
    else $error("data == 8'hFF is illegal!");
end
```

---

## Debug Challenge

**Original (broken) code:**
```systemverilog
assert property @(posedge clk) a |-> b;
```

**Bug:** The property expression must be enclosed in parentheses after `assert property`. The clock specification (`@(posedge clk)`) must be inside the parentheses or inside a named property block, not between `assert property` and the expression.

**Fixed code:**
```systemverilog
assert property (@(posedge clk) a |-> b);
```

**Explanation:** The syntax for a concurrent assertion is `assert property (<property-expression>)`. The clocking event is part of the property expression, so the entire `@(posedge clk) a |-> b` must sit inside the parentheses. Placing `@(posedge clk)` outside the parentheses is a syntax error. For cleaner code, using a named `property` block is recommended but the inline form is also valid when parenthesised correctly.
