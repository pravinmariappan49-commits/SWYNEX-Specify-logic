#!/usr/bin/env bash
# Reproduce everything: original CSV -> truth table -> HDL simulation -> validation results
set -euo pipefail
cd "$(dirname "$0")"
python3 scripts/gen_truth_table.py
iverilog -g2005 -o outputs/sim.vvp rtl/ctrl_logic.v tb/tb_ctrl_logic.v
vvp outputs/sim.vvp | tee logs/sim.log
python3 scripts/fill_validation.py
