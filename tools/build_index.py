#!/usr/bin/env python3
"""One row per build in runs/, so later rounds can find builds to mine or interview.
Usage: tools/build_index.py   (writes scores/build-index.tsv; rerun after every round)
Columns: round, build, app, docs set, model, exit code, minutes, errors, docs KB read,
         session kept (yes/no), interview files (names under interview/ or interview-*.txt)."""
import os, sys, glob
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from build_metrics import one

def read(d, f, default=''):
    p = os.path.join(d, f)
    return open(p).read().strip() if os.path.exists(p) else default

rows = []
for d in sorted(glob.glob(os.path.join(ROOT, 'runs', '*', '*'))):
    if not os.path.exists(os.path.join(d, 'stream.jsonl')):
        continue
    rnd, name = d.split(os.sep)[-2:]
    try:
        m = one(d)
    except Exception:
        m = dict(min='', errors='', docs_kb='')
    talks = sorted(os.path.basename(x) for x in glob.glob(os.path.join(d, 'interview*')))
    rows.append([rnd, name, name.rstrip('0123456789'), read(d, 'docs_version'), read(d, 'model', 'claude-opus-5-5'),
                 read(d, 'exit_code'), m['min'], m['errors'], m['docs_kb'],
                 'yes' if read(d, 'session_id') else 'no', ','.join(talks)])
out = os.path.join(ROOT, 'scores', 'build-index.tsv')
with open(out, 'w') as f:
    f.write('round\tbuild\tapp\tdocs\tmodel\texit\tmin\terrors\tdocs_kb\tsession\tinterviews\n')
    for r in rows:
        f.write('\t'.join(str(x) for x in r) + '\n')
print(f'{len(rows)} builds -> {out}')
