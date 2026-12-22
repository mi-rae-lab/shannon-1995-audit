"""Translate every archived decimal interval into an exact Lean type check."""
import csv
import re
from pathlib import Path

from source_check import read_filter_boundary
from fractions import Fraction

if read_filter_boundary() != '0.01':
    raise ValueError("Unexpected F threshold")
rows = list(csv.DictReader(Path("results/probabilities.csv").open(encoding="utf-8")))
cases = [
    ('F(3,21) upper tail at 0.01', 'fTail (1/100)', 'fPrecise'),
    ('t(7) two-sided at -3.17', 'tTwo (317/100)', 'tPrecise'),
    ('t(7) lower tail at -3.17', '(∫ t in Set.Iio (-(317/100:ℝ)), tKernel t / (2*tTotal))', 'tLowerPrecise'),
    ('critical F(3,21), upper 1%', 'fTail c = 1/100', 'sharpCritical'),
    ('critical t(7), two-sided 5%', 'tTwo c = 1/20', 'uniqueT05'),
    ('critical t(7), two-sided 1%', 'tTwo c = 1/100', 'uniqueT01'),
    ('critical t(7), one-sided 1%', 'tTwo c / 2 = 1/100', 'uniqueTOneSided01'),
]
lines = ["import ShannonAnalytic", "open ShannonAnalytic MeasureTheory", ""]
for i, (row, (expected, expr, name)) in enumerate(zip(rows, cases, strict=True)):
    if row["quantity"] != expected:
        raise ValueError(f"Unexpected row {i+1}")
    digits = 20 if i < 3 else 12
    def rational(k):
        s = row[k]
        if not re.fullmatch(r'[0-9]+\.[0-9]{'+str(digits)+'}', s):
            raise ValueError(f"Invalid precision for {expected}")
        return f"{int(s.replace('.',''))}/{10**digits}"
    lo, hi = rational('lower'), rational('upper')
    if Fraction(hi) - Fraction(lo) != Fraction(1, 10**digits):
        raise ValueError(f"Wrong interval width for {expected}")
    stmt = (f"{lo} < {expr} ∧ {expr} < {hi}" if i < 3 else
            f"∃! c : ℝ, {expr} ∧ {lo} < c ∧ c < {hi}")
    lines.extend([f"-- {expected}", f"example : {stmt} := {name}", ""])
print("\n".join(lines))
