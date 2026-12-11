"""Step 1-2: validate inputs, derive truth table, emit vectors for the HDL testbench.
Never repairs or replaces bad/missing values - rows with problems are REJECTED and reported."""
import csv, pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
FIELDS = ["case_id", "reset", "enable", "input_a", "input_b", "expected_output"]

def validate_row(row):
    errs = []
    for f in FIELDS:
        v = row.get(f)
        if v is None or v.strip() == "":
            errs.append(f"{f} missing/empty")
        elif f != "case_id" and v not in ("0", "1"):
            errs.append(f"{f}='{v}' not in {{0,1}}")
    return errs

def logic(reset, enable, a, b):            # y = ~reset & enable & a & b
    return int((not reset) and enable and a and b)

log = []
rows = list(csv.DictReader(open(ROOT / "inputs/practice-data.csv", newline="")))
assert list(rows[0].keys()) == FIELDS, "unexpected header"
bad = [(r["case_id"], validate_row(r)) for r in rows if validate_row(r)]
assert len(rows) == 16 and not bad, f"practice data problem: {bad}"
combos = {(r["reset"], r["enable"], r["input_a"], r["input_b"]) for r in rows}
assert len(combos) == 16, "practice data is not exhaustive"

matches = 0
with open(ROOT / "outputs/truth_table.csv", "w", newline="") as t, \
     open(ROOT / "outputs/vectors.mem", "w") as m:
    w = csv.writer(t)
    w.writerow(["case_id", "reset", "enable", "input_a", "input_b",
                "expected_output_given", "output_from_equation", "match"])
    for r in rows:
        rs, en, a, b, exp = (int(r[k]) for k in FIELDS[1:])
        d = logic(rs, en, a, b)
        matches += (d == exp)
        w.writerow([r["case_id"], rs, en, a, b, exp, d, "yes" if d == exp else "NO"])
        m.write(f"{rs}{en}{a}{b}{exp}\n")
log.append(f"RESULT,V04_csv_truth_table,16,{matches},equation vs expected_output column in practice-data.csv")

# Synthetic missing-input / constraint-violation rows (CSV level)
tid = {"S01": "T02_csv_missing", "S02": "T03_csv_violation", "S03": "T01_csv_control"}
for r in csv.DictReader(open(ROOT / "inputs/synthetic-cases.csv", newline="")):
    errs = validate_row(r)
    obs = "REJECT" if errs else "ACCEPT"
    note = "; ".join(errs) if errs else "valid row, evaluated normally"
    log.append(f"RESULT,{tid[r['case_id']]},{r['expected_status']},{obs},{r['case_id']}: {note}")

(ROOT / "logs/csv_check.log").write_text("\n".join(log) + "\n")
print("\n".join(log))
