#!/usr/bin/env bash
# Verify both libraries from the release sources. Leave tracked evidence intact.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if [[ -x .lean-local/lean-4.37.1-linux/bin/lean ]]; then
    source ./activate-lean.sh
    root="$PWD"
    (cd .lean-local/lean-4.37.1-linux && sha256sum -c "$root/verification/toolchain.sha256")
fi
export LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-16}"
rev=6be762c4573d467cf3159beda61a8e74cc269a36
[[ $(lean --githash) == "$rev" ]]
[[ $(cat lean-toolchain) == 'leanprover/lean4:v4.37.1' ]]
out=build-evidence
mkdir -p "$out"
python3 -VV
python3 -B - <<'PY'
import sys
if sys.implementation.name != "cpython" or sys.version_info[:3] != (3,14,4):
    raise SystemExit("Full verification requires CPython 3.14.4")
PY
python3 -B source_check.py
lean --version
lake --version
lake build ShannonExact ShannonAnalytic
[[ $(lake env lean --githash) == "$rev" ]]
python3 -B inputs_check.py
for file in ShannonExact/*.lean ShannonExact.lean ShannonAnalytic/*.lean ShannonAnalytic.lean; do
    echo "Strict source check $file"
    lake env lean -DwarningAsError=true "$file"
done
python3 -B check_endpoints.py > "$out/Generated.lean"
cmp "$out/Generated.lean" Endpoints.lean
lake env lean -DwarningAsError=true Endpoints.lean
echo 'All seven pairs of archived decimal endpoints type-check in Lean.'
python3 -B negative_check.py
lake env lean -DwarningAsError=true Check.lean > "$out/axioms.txt"
lake env lean -DwarningAsError=true CheckAnalytic.lean >> "$out/axioms.txt"
python3 -B - <<'PY'
from pathlib import Path
import re
allowed = {'propext', 'Classical.choice', 'Quot.sound'}
rows = iter(Path('build-evidence/axioms.txt').read_text().splitlines())
for file, count in [('Check.lean', 29), ('CheckAnalytic.lean', 88)]:
    names = re.findall(r'^#print axioms (\S+)', Path(file).read_text(), re.M)
    if len(names) != count or len(set(names)) != count or next(rows) != '"4.37.1"':
        raise SystemExit(f'Unexpected count or version for {file}')
    for name in names:
        row = next(rows)
        if not row.startswith("'" + name + "' "):
            raise SystemExit(f'Unexpected theorem for {name}')
        if row.endswith('does not depend on any axioms'):
            continue
        m = re.search(r'depends on axioms: \[([^\]]+)\]$', row)
        if not m or set(m[1].split(', ')) - allowed:
            raise SystemExit(row)
if list(rows):
    raise SystemExit('Unexpected additional axiom output')
print('All 117 listed theorems passed the standard axiom check.')
PY
cmp "$out/axioms.txt" verification/axioms.txt
lake env lean -DwarningAsError=true Inspect.lean > "$out/dependencies.jsonl"
cmp "$out/dependencies.jsonl" verification/dependencies.jsonl
echo 'Both axiom inventories and the combined dependency scan match the archive.'
for module in ShannonExact ShannonAnalytic; do
    if [[ "$module" == ShannonExact ]]; then
        list=Check.lean
    else
        list=CheckAnalytic.lean
    fi
    lake env leanchecker --verbose "$module"
    mapfile -t thms < <(awk '/^#print axioms / {print $3}' "$list")
    lake env leanexport "$module" -- "${thms[@]}" > "$out/$module.ndjson"
    python3 -B replay.py "$out/$module.ndjson" | tee "$out/$module-replay.txt"
done
python3 -B proof_registry.py --check
python3 -B -m unittest -v exact_bounds test_source_check test_proof_registry
python3 -B reproduce.py --check
python3 -B crosscheck.py
python3 -B exact_bounds.py --all > "$out/interval_results.txt"
cmp "$out/interval_results.txt" verification/interval_results.txt
head -10 "$out/interval_results.txt"
tail -1 "$out/interval_results.txt"
echo 'All checks passed.'
