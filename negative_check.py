"""Require Lean to reject a one-unit change to each lower numerator."""
from pathlib import Path
import re
import subprocess

output = Path('build-evidence')
output.mkdir(exist_ok=True)
changed = []
lines = Path('Endpoints.lean').read_text().splitlines()
for i, line in enumerate(lines):
    if line.startswith('example : '):
        lines[i], n = re.subn(r'\b(\d{12,})/100000000000',
                              lambda m: str(int(m[1])+1)+'/100000000000', line, count=1)
        if n != 1:
            raise ValueError(line)
        changed.append(i+1)
bad = output / 'Invalid.lean'
bad.write_text('\n'.join(lines)+'\n')
run = subprocess.run(['lake','env','lean','-DwarningAsError=true',str(bad)],
                     text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(output/'negative.txt').write_text(run.stdout)
failures = re.findall(r'Invalid\.lean:(\d+):\d+: error: Type mismatch',run.stdout)
if run.returncode == 0 or len(changed) != 7 or list(map(int, failures)) != changed:
    raise RuntimeError('Unexpected negative-control result. Review build-evidence/negative.txt.')
print('Lean rejected all seven one-unit endpoint edits at the expected lines.')
