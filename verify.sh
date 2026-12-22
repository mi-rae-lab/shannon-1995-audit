#!/usr/bin/env bash
# Run on your own project in the current shell sandbox. No elevated privileges.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if [[ -x .lean-local/lean-4.37.1-linux/bin/lean ]]; then
    source ./activate-lean.sh
fi
export LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-16}"
[[ $(lean --githash) == '6be762c4573d467cf3159beda61a8e74cc269a36' ]]
[[ $(cat lean-toolchain) == 'leanprover/lean4:v4.37.1' ]]
mkdir -p verification
python3 -VV
python3 -B - <<'PYTHON'
import sys
if sys.implementation.name != "cpython" or sys.version_info[:3] != (3,14,4):
    raise SystemExit("Full verification requires CPython 3.14.4")
PYTHON
python3 -B source_check.py
lean --version
lake --version
lake build ShannonExact
[[ $(lake env lean --githash) == '6be762c4573d467cf3159beda61a8e74cc269a36' ]]
python3 -B inputs_check.py
for file in ShannonExact/*.lean ShannonExact.lean; do
    echo "Strict source check $file"
    lake env lean -DwarningAsError=true "$file"
done
lake env lean -DwarningAsError=true Check.lean | tee verification/axioms.txt
python3 -B - <<'PY'
from pathlib import Path
import re
text = Path('verification/axioms.txt').read_text()
names = re.findall(r'^#print axioms (\S+)',Path('Check.lean').read_text(),re.M)
if len(names)!=29 or len(set(names))!=29 or text.splitlines()[0]!='"4.37.1"':
    raise SystemExit('Unexpected count or version')
for n in names:
    x=[line for line in text.splitlines() if line.startswith("'"+n+"' ")]
    if len(x)!=1: raise SystemExit(n)
    line=x[0]
    if line.endswith('does not depend on any axioms'):continue
    m=re.search(r'depends on axioms: \[([^\]]+)\]$',line)
    if not m or set(m[1].split(', '))-{'propext','Classical.choice','Quot.sound'}:
        raise SystemExit(line)
print('29 named theorems, only the three permitted standard axioms.')
PY
lake env lean -DwarningAsError=true Inspect.lean > verification/dependencies.jsonl
python3 -B proof_registry.py --check
lake env leanchecker --verbose ShannonExact
mapfile -t thms < <(awk '/^#print axioms / {print $3}' Check.lean)
lake env leanexport ShannonExact -- "${thms[@]}" > verification/proofs.ndjson
python3 -B replay.py verification/proofs.ndjson | tee verification/replay.txt
python3 -B -m unittest -v exact_bounds test_source_check test_proof_registry
python3 -B reproduce.py --check
python3 -B crosscheck.py
python3 -B exact_bounds.py --all > verification/interval_results.txt
head -10 verification/interval_results.txt
tail -1 verification/interval_results.txt
