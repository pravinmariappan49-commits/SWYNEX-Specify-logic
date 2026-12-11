"""Step 4: build validation-results.csv from the two logs. pass_fail is computed, never typed."""
import csv, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
R = {}
for logf in ("csv_check.log", "sim.log"):
    for line in (ROOT / "logs" / logf).read_text().splitlines():
        if line.startswith("RESULT,"):
            _, id_, exp, obs, note = line.split(",", 4)
            R[id_] = (exp, obs, note, logf)

def combine(title, expected, ids):
    obs = [R[i][1] for i in ids]
    ok = all(R[i][0] == R[i][1] for i in ids)
    ev = "; ".join(f"{R[i][3]}: {i}" for i in ids)
    return [title, expected, " | ".join(f"{i}={o}" for i, o in zip(ids, obs)), "PASS" if ok else "FAIL", ev]

rows = [
 ["T01"] + combine("Normal input", "reset=0,enable=1,a=1,b=1 -> y=1 (comb, reg, CSV control ACCEPT)",
        ["T01_comb_T08", "T01_reg_T08", "T01_csv_control"]),
 ["T02"] + combine("Missing or empty input", "empty CSV field REJECTED, not repaired; floating (Z) input -> y=0",
        ["T02_csv_missing", "T02_comb_Z", "T02_reg_Z"]),
 ["T03"] + combine("Constraint violation", "a=2 REJECTED in CSV; X on input_a/reset -> y=0 (no X reaches output)",
        ["T03_csv_violation", "T03_comb_Xa", "T03_comb_Xreset", "T03_reg_Xreset"]),
 ["V04"] + combine("Exhaustive combinational (extra)", "16/16 rows match practice-data.csv",
        ["V04_csv_truth_table", "V04_comb_all16"]),
 ["V05"] + combine("Exhaustive registered (extra)", "16/16 rows match after rising edge", ["V05_reg_all16"]),
 ["V06"] + combine("Reset priority (extra)", "reset=1,enable=1,a=1,b=1 -> y=0", ["V06_comb_T16", "V06_reg_T16"]),
 ["V07"] + combine("Synchronous reset timing (extra)", "output holds 1 until next edge, then 0",
        ["V07_before_reset", "V07_reset_asserted_no_edge_yet", "V07_after_edge"]),
]
with open(ROOT / "outputs/validation-results.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["test_id", "test_case", "expected", "observed", "pass_fail", "evidence"])
    w.writerows(rows)
for r in rows: print(r[0], r[4], "-", r[1])
