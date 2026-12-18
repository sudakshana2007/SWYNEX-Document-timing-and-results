#!/usr/bin/env bash
# Live demonstration of Task 03. Run from this folder: bash demo.sh   (needs Icarus Verilog, python3)
set -e
cd "$(dirname "$0")"
echo "=== 1. Inputs (all synthetic / supplied) ==="
echo "practice data rows: $(($(wc -l < inputs/practice-data_original.csv)-1))   (inputs/practice-data_original.csv)"
echo "Task 01 truth table rows: $(($(wc -l < from_task01_truth_table/truth_table.csv)-1))"
echo
echo "=== 2. Compile and simulate (testbench vs Task 02 design) ==="
mkdir -p evidence
start=$(date +%s.%N)
iverilog -g2012 -Wall -o evidence/sim.vvp from_task02_verilog/logic_ctrl.v tb_logic_ctrl.v
vvp evidence/sim.vvp > evidence/sim-log.txt
end=$(date +%s.%N)
rm -f evidence/sim.vvp
python3 -c "print('wall-clock time for compile + simulate: %.2f s' % ($end-$start))"
echo
echo "=== 3. Result ==="
grep -E "N01|N02" evidence/sim-log.txt
grep -E "====|STATUS" evidence/sim-log.txt
python3 - << 'PY'
import csv, collections
rows = list(csv.DictReader(open("evidence/tb_report.csv")))
c = collections.OrderedDict()
for r in rows: c.setdefault(r["group"], [0, 0]); c[r["group"]][r["status"] != "PASS"] += 1
print(f"{'group':15s} pass fail")
for g, (p, f) in c.items(): print(f"{g:15s} {p:4d} {f:4d}")
PY
echo
echo "=== 4. Key row: practice case T08 (the only row with output 1) ==="
grep -E "COMB_T08|REG_T08|TT1_T08" evidence/sim-log.txt
echo
echo "=== 5. Does the testbench really catch faults? Break the design on purpose ==="
tmp=$(mktemp -d); mkdir -p $tmp/evidence $tmp/from_task02_verilog
cp -r inputs from_task01_truth_table tb_logic_ctrl.v $tmp/
sed 's/assign q_comb = ~reset & enable/assign q_comb = enable/' from_task02_verilog/logic_ctrl.v > $tmp/from_task02_verilog/logic_ctrl.v
echo "fault injected: reset ignored in q_comb"
( cd $tmp && iverilog -g2012 -o evidence/m.vvp from_task02_verilog/logic_ctrl.v tb_logic_ctrl.v && vvp evidence/m.vvp | grep -E "FAIL|STATUS|failures:" )
rm -rf $tmp
echo
echo "=== 6. Timing artifacts ==="
python3 timing/timing_from_vcd.py
echo "see timing/waveform.png and timing/clock_edges.csv"
