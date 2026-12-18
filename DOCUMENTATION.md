# Task 03: Timing, Results, Assumptions, Decisions, Inputs and Demonstration

All data is synthetic. Numbers below come from the recorded run (`evidence/sim-log.txt`, `evidence/tb_report.csv`, `timing/clock_edges.csv`).

## 1. Timing and results

### 1.1 Simulated time (testbench clock)
| Item | Value | How it comes about |
|------|-------|--------------------|
| Clock period | 10 ns | inputs settle 2 ns, clock high 5 ns, clock low 3 ns (`task tick` in the testbench) |
| Time scale | 1 ns / 1 ps | `` `timescale 1ns/1ps `` |
| Power-up check | at 1 ns | `q_reg` must be 0 before any clock edge |
| Combinational sweeps | 1 ns to 33 ns | 16 practice rows, then 16 Task 01 truth-table rows, 1 ns each |
| First rising edge | 35 ns | after the sweeps plus the 2 ns settle |
| Registered phase | edges 1 to 16 at 35, 45, ... 185 ns | one edge per practice row, 10 ns apart |
| Validation / reset phase | edges 17 to 20 at 195, 208, 219, 229 ns | edge spacing is irregular here because the non-clocked checks (CSV rejection, floating input, reset priority) run between edges |
| Last signal change | 234 ns | from `wave.vcd` |
| Simulation end (`$finish`) | 237 ns | 3 ns after the last clock pulse |
| Rising edges in total | 20 | `timing/clock_edges.csv` |

**Output timing observed:** `q_reg` changes at the same simulated instant as the clock edge that causes it (the design has no modeled delay). It rose at 105 ns (practice row T08, edge 8), was cleared by the synchronous reset at 115 ns (edge 9), rose again at 195 ns (edge 17) and was cleared at 219 ns (edge 19). Edges 18 and 20 changed nothing, as expected. The waveform is `timing/waveform.png`.

### 1.2 Wall-clock time (real time to run)
Measured with `date` around the commands, three runs on the sandbox machine used for this work:

| Run | Compile | Simulate |
|-----|---------|----------|
| 1 (cold) | 0.282 s | 0.517 s |
| 2 | 0.011 s | 0.009 s |
| 3 | 0.010 s | 0.009 s |

The full `demo.sh` (compile + simulate) took 0.02 s warm. Expect your machine to differ; the first run is slower because of cold file caches.

### 1.3 Results
57 checks, **57 PASS, 0 FAIL**. Final log line: `TESTBENCH STATUS: COMPLETE - ALL TESTS PASSED`.

| Group | Checks | Result |
|-------|:------:|--------|
| POWERUP | 1 | 1 pass |
| COMBINATIONAL (q_comb vs expected_output) | 16 | 16 pass |
| TASK01_TT (q_comb vs Task 01 truth table) | 16 | 16 pass |
| REGISTERED (q_reg after edge) | 16 | 16 pass |
| VALIDATION (normal, blank field, value 2, floating input) | 4 | 4 pass |
| RESET (priority, sync timing x2, enable=0) | 4 | 4 pass |

Fault sensitivity: four deliberately broken copies of the design produced 3, 23, 4 and 4 failing checks (`evidence/mutation-check.txt`). Full tables: `Task03_Testbench_Report.xlsx`.

### 1.4 What timing is not claimed
The design is simulated at RTL with zero delay. There is **no** setup/hold, propagation-delay, clock-skew or maximum-frequency analysis, so the 10 ns period is a testbench choice, not a timing-closure result.

## 2. Assumptions and decisions

### 2.1 Assumptions (carried from Tasks 01 and 02)
1. The practice data has no clock, so I assumed: one clock, rising edge, synchronous active-high reset, reset priority over enable and both inputs, power-up value 0.
2. Inputs are single bits, strictly 0 or 1, and stable around the clock edge.
3. A missing or non-binary value is an error to report, never to replace silently (the learning guide says not to replace missing values).
4. `case_id` is a text label only.
5. The Task 03 practice data equals the Task 01 and Task 02 data (checked with `diff`: identical).

### 2.2 Decisions and the reason for each
| Decision | Reason |
|----------|--------|
| Reuse the Task 02 `logic_ctrl.v` unchanged | The learning guide says to begin from the preceding task output; testing a modified design would not test Task 02 |
| Write a new, larger testbench (57 checks) instead of reusing the Task 02 one (24) | Task 03 is about simulating testbench cases and comparing outputs; added the registered-output, Task 01 cross-check and power-up groups |
| Use the Task 01 truth table as a second, independent reference | Two references catch a mistake that a single one could share with the design |
| Compare with `===` instead of `==` | `==` returns unknown for `x`/`z`, which could hide a failure; `===` compares them exactly |
| Wait 2 ns before each clock edge | Earlier work showed a race when inputs and clock change in the same instant |
| Reject missing/invalid values in the CSV parser | The module's ports are single bits, so only the file reader can see a blank or a 2 |
| Create `synthetic-negative-cases.csv` | The supplied data has no missing or invalid rows; needed for the required missing-input and constraint cases; labeled synthetic |
| Add four fault-injection checks | To show a passing run can also fail when the design is wrong |
| Excel totals as formulas | The workbook recalculates; only the four failure counts are typed in (noted in the file) |
| Icarus Verilog | Open source, runs locally, no account or network needed to simulate |
| Converted input line endings CRLF to LF | The Verilog file reader needed it; values unchanged |

### 2.3 A mistake found and fixed
While checking the Excel totals I found one test (V04) recorded in the wrong column: its description contained a comma and split the CSV row. I removed the comma, reran the simulation, the fault checks and the workbook build. All numbers here are from after the fix.

## 3. Inputs: supplied or licensed only
| Input | Source |
|-------|--------|
| `practice-data.csv` (16 rows), `data-dictionary.csv`, `validation-template.csv`, task PDFs | Supplied with the task (fictional practice case) |
| `truth_table.csv` | My Task 01 output, derived from the supplied practice data |
| `logic_ctrl.v` | My Task 02 output |
| `synthetic-negative-cases.csv` | Created by me: two synthetic rows (blank field, value 2), labeled synthetic |

- No real student, customer or client data; no credentials, keys or personal information in any file.
- No data was downloaded from any website or account. Network access was used only to install the simulation tools from the Ubuntu package archive.
- Tools are open-source: Icarus Verilog (GPL), Python with matplotlib and openpyxl. (Yosys and GHDL, used in earlier tasks, are also open source.) Please confirm the licenses yourself if your course requires it.

## 4. Demonstration
Run `bash demo.sh` from this folder. It prints, in order: the inputs, the compile + simulate time, the result table, the key row T08 (the only case with output 1), a live fault injection that makes the testbench report FAILED, and the timing files it regenerates. A recorded transcript is in `evidence/demo-output.txt`; the waveform is `timing/waveform.png`.

I cannot record a video from here. If your instructor wants a recording, screen-record `bash demo.sh` followed by opening `timing/waveform.png` and `Task03_Testbench_Report.xlsx` (the Summary sheet).
