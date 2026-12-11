# Task 01 - Specify logic (Digital controller, simulated)

**Everything here is synthetic practice data (Swynex VLSI Design Internship, Curriculum V2 / Task 01).**
No credentials, personal data, or real systems are used.

## 1. Result in one line

`y = ~reset & enable & input_a & input_b` — the output is 1 only when reset is released and enable, input_a and input_b are all 1.
This reproduces all 16 `expected_output` values in `practice-data.csv` (16/16).

## 2. Truth table (deliverable)

Full machine-readable version: `outputs/truth_table.csv`.

| case_id | reset | enable | input_a | input_b | output |
|---|---|---|---|---|---|
| T01 | 0 | 0 | 0 | 0 | 0 |
| T02 | 0 | 0 | 0 | 1 | 0 |
| T03 | 0 | 0 | 1 | 0 | 0 |
| T04 | 0 | 0 | 1 | 1 | 0 |
| T05 | 0 | 1 | 0 | 0 | 0 |
| T06 | 0 | 1 | 0 | 1 | 0 |
| T07 | 0 | 1 | 1 | 0 | 0 |
| **T08** | **0** | **1** | **1** | **1** | **1** |
| T09 | 1 | 0 | 0 | 0 | 0 |
| T10 | 1 | 0 | 0 | 1 | 0 |
| T11 | 1 | 0 | 1 | 0 | 0 |
| T12 | 1 | 0 | 1 | 1 | 0 |
| T13 | 1 | 1 | 0 | 0 | 0 |
| T14 | 1 | 1 | 0 | 1 | 0 |
| T15 | 1 | 1 | 1 | 0 | 0 |
| T16 | 1 | 1 | 1 | 1 | 0 |

Compact form: `reset=1` -> output 0 (don't-care on the rest). `reset=0` -> output = enable AND input_a AND input_b.

## 3. Clock / reset assumptions and decisions

The practice file has **no clock column**, so the truth table is the *steady-state* function sampled at a rising clock edge.

| ID | Assumption / decision | Why |
|---|---|---|
| A1 | One clock `clk`, rising-edge active, one clock domain. Simulation uses a 10 ns period, which is arbitrary — no frequency is given in the brief. | Simplest consistent reading; no timing data supplied. |
| A2 | Reset `reset` is **active-high** and **synchronous**: it takes effect at the next rising edge. | Reset is a plain data column evaluated with the other inputs. Async reset is a valid alternative, not chosen. |
| A3 | **Reset has priority** over enable/input_a/input_b. | Row T16 (all inputs 1, reset=1) expects 0. |
| A4 | `ctrl_comb` is the combinational reference (= the truth table). `ctrl_reg` registers it; output is read after the clock edge. | Shows the table holds both combinationally and clocked. |
| A5 | At power-up the registered output is undefined until the first edge with `reset=1`; reset is assumed asserted for at least one edge at start. | Standard practice; no reset-at-power-up data supplied. |
| A6 | Inputs are 1-bit and only 0 or 1. | `data-dictionary.csv` shows 0/1 values. |
| D4 | **Decision:** if any input is X/Z (unknown/floating) the output is forced to **0** (fail-safe). In CSV data, an empty or non-0/1 value is **rejected and reported, never replaced**. | Brief: "do not silently replace missing values". |

## 4. Workflow (original -> output)

```
inputs/practice-data.csv   (original, unmodified)
        |  scripts/gen_truth_table.py   (validate -> derive equation -> compare)
        v
outputs/truth_table.csv  +  outputs/vectors.mem
        |  rtl/ctrl_logic.v + tb/tb_ctrl_logic.v   (Icarus Verilog 12.0)
        v
logs/sim.log , logs/csv_check.log
        |  scripts/fill_validation.py   (pass/fail computed from logs)
        v
outputs/validation-results.csv
```

**Reproduce:** `bash run_all.sh` (needs Python 3 and `iverilog`; on Ubuntu `sudo apt install iverilog`).

## 5. Validation (see `outputs/validation-results.csv`)

| Test | Case | Expected | Result |
|---|---|---|---|
| T01 | Normal: reset=0, enable=1, a=1, b=1 | y=1 | PASS |
| T02 | Missing input: empty CSV field (S01) and floating Z on input_b | CSV row rejected; y=0 | PASS |
| T03 | Constraint violation: input_a=2 in CSV (S02); X on input_a/reset | CSV row rejected; y=0 | PASS |
| V04/V05 | All 16 rows, combinational and registered | 16/16 | PASS |
| V06 | Reset priority (T16) | y=0 | PASS |
| V07 | Synchronous reset timing | holds 1 until edge, then 0 | PASS |

`pass_fail` values are computed by script from the logs, not typed by hand. `logs/mutation_check.log` shows the tests **fail** when the logic is deliberately broken (T02, T03, V04, V06), so a pass is meaningful.
Synthetic rows S01-S03 live in `inputs/synthetic-cases.csv` and are labelled SYNTHETIC. Note: template IDs T01-T03 are *test* IDs and are unrelated to the practice `case_id` values T01-T16.

## 6. Limitations

- Functional RTL simulation only: no synthesis, timing analysis, setup/hold, or metastability analysis.
- The function is inferred from the 16 rows. Because they cover every 1-bit combination, the spec is complete for 0/1 inputs, but the *meaning* (an enabled AND gate with reset override) is my interpretation.
- Sync-vs-async reset and the X/Z fail-safe are documented design decisions, not facts from the brief; change them in A2/D4 if the reviewer expects otherwise.
- X/Z handling is a simulation concept; real hardware has no X, so the "missing input" in silicon would need a pull-down/pull-up decision.
