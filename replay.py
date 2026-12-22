"""Replay the project's own trusted export with the checkers bundled in Lean 4.37.1.
Use only on an export you built yourself. No isolation is added by this script.
"""
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from pathlib import Path
import json, subprocess, sys, tempfile

LEAN_REV = '6be762c4573d467cf3159beda61a8e74cc269a36'
LEGAL = ["propext","Classical.choice","Quot.sound"]

def main(path):
    src = Path(path).resolve(strict=True)
    with src.open('rb') as f:
        meta = json.loads(f.readline())['meta']['lean']
    if meta != {'version':'4.37.1','githash':LEAN_REV}:
        raise ValueError('Expected the official Lean v4.37.1 export')
    lean = subprocess.check_output(['lean','--githash'], text=True).strip()
    if lean != LEAN_REV:
        raise RuntimeError('Select Lean v4.37.1 first')
    bindir = Path(subprocess.check_output(['lean','--print-prefix'],text=True).strip()) / 'bin'
    print('Official Lean', meta['version'], 'commit', lean)
    print('NDJSON SHA256', sha256(src.read_bytes()).hexdigest(), flush=True)
    def run(cmd):
        p = subprocess.run([str(bindir / cmd[0]), *cmd[1:]], text=True, capture_output=True)
        msg = (p.stdout+'\n'+p.stderr).strip().replace(str(src),src.name)
        return cmd[0], p.returncode, msg
    with tempfile.TemporaryDirectory() as temp:
        cfg=Path(temp)/'nanoda.json'
        cfg.write_text(json.dumps(dict(use_stdin=False,export_file_path=str(src),
            permitted_axioms=LEGAL,unpermitted_axiom_hard_error=True,num_threads=4,
            nat_extension=True,string_extension=True)))
        jobs=[['leanchecker','--from-export',str(src)],
              ['leanchecker-paranoid','--from-export',str(src)],
              ['lean4lean','--import',str(src)], ['nanoda_bin',str(cfg)],
              ['con-leche',str(src)], ['con-ron',str(src)]]
        with ThreadPoolExecutor(max_workers=3) as pool:
            status = list(pool.map(run,jobs))
    for name,code,output in status:
        print(f'{name}  exit={code}')
        if output: print(output[:2000])
    if any(code!=0 for _,code,_ in status):
        raise SystemExit(1)
    print('All six processes accepted the same export.')

if __name__=='__main__':
    main(sys.argv[1])
