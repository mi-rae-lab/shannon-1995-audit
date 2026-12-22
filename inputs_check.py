"""Verify release pins and cross-check all 51 entries and analytical coefficients."""
from pathlib import Path
from fractions import Fraction as Q
import json, re, subprocess
from exact_bounds import TABLES, MARKS, check
from source_check import read_filter_boundary
boundary = Q(read_filter_boundary())
rev = '58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf'
manifest=json.loads(Path('lake-manifest.json').read_text())
packages={p['name']:p for p in manifest['packages']}
mathlib=packages['mathlib']
if mathlib['type']=='path':
    root=Path(mathlib['dir'])
    check(root==Path('.lean-local/mathlib4-4.37.1'),'unexpected local path')
    import hashlib
    import lzma
    lock=Path('source-lock.sha256').read_bytes()
    check(lock==lzma.decompress(Path('verification/local/source-lock.sha256.xz').read_bytes()),
          'dependency hashes differ from the archived list')
    lines=lock.decode().splitlines()
    check(len(lines)==10214,'unexpected source hash count')
    for line in lines:
        expected, filename=line.split('  ',1)
        check(hashlib.sha256(Path(filename).read_bytes()).hexdigest()==expected,filename)
    print(len(lines),'local dependency hashes match the archived list. Mathlib commit',rev)
else:
    root=Path('.lake/packages/mathlib')
    check(mathlib['rev']==rev, 'wrong Mathlib manifest revision')
    for n,p in packages.items():
        b=Path('.lake/packages')/n
        check(subprocess.check_output(['git','-C',str(b),'rev-parse','HEAD'],text=True).strip()==p['rev'],n)
    print('Git dependencies at locked commits. Mathlib commit',rev)
check((root/'lean-toolchain').read_text().strip()=='leanprover/lean4:v4.37.1','toolchain mismatch')
deps=json.loads((root/'lake-manifest.json').read_text())['packages']
check(len(deps)==8 and len(packages)==9,'unexpected dependency count')
for p in deps:
    other=packages[p['name']]
    if other['type']=='path':
        check(Path(other['dir'])==Path('.lean-local/packages')/p['name'],p['name'])
    else:
        check(p['rev']==other['rev'],p['name'])
source=Path('ShannonExact/Thresholds.lean').read_text()
for t,rows in TABLES.items():
    block=source.split('def table'+t+' : List Entry := [',1)[1].split(']',1)[0]
    encoded=[(int(v),m.replace('blank','.')) for v,m in re.findall(r'\((-?\d+),\.(a|b|blank)\)',block)]
    check(encoded==list(zip(sum(rows,()),''.join(MARKS[t]),strict=True)),t)
print('All 51 signed inputs and marks agree between Lean and Python.')
for q,n,target in [(boundary/7,10,-Q(462029512702912387446352152817402900,491168317888233427831341145731662553)),
                   (Q(100489,70000),3,Q(8323557015410000,14866555105920507))]:
    a,b=Q(1),Q(0)
    for j in range(1,n+1):
        a*=Q(2*j-1,2*j)
        b+=1/(2*j*a*(1+q)**j)
    if n==10:b-=1/(a*(1+q)**11)
    check(b==target,'coefficient mismatch')
    txt=Path('ShannonExact/Tails.lean').read_text()
    # Each analytic identity must use the signed coefficient in the same fraction.
    sign='-' if b<0 else '+'
    term=sign+'('+str(abs(b.numerator))+'/'+str(b.denominator)+')*y'
    names=['f_boundary','f_nonrejection'] if n==10 else ['t_boundary']
    for name in names:
        header=txt.split('theorem '+name+' (',1)[1].split(':= by',1)[0]
        check(term in ''.join(header.split()),'coefficient mismatch in '+name)
print('Both tail coefficients agree with the exact integration recurrence.')
