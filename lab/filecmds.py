#!/usr/bin/env python3
"""Shell use per arm: bash calls, file commands (mkdir, rm, ls, ...) and denied calls per run.
Usage: lab/filecmds.py "experiments/<exp>/results/<batch>/*" [...]   (quote the globs)"""
import gzip, json, re, sys, glob, collections
FILE = re.compile(r'(^|[;&|]\s*)(mkdir|rm|mv|cp|find|ls|cat|grep|curl|python3?)\b')
for exp_glob in sys.argv[1:]:
    agg = collections.defaultdict(lambda: [0, 0, 0, 0])  # runs, bash calls, file-cmd calls, denied
    for d in glob.glob(exp_glob):
        r = json.load(open(d + '/result.json')); arm = r['arm']
        uses, res = {}, {}
        for line in gzip.open(d + '/transcript.jsonl.gz', 'rt', errors='replace'):
            try: ev = json.loads(line)
            except: continue
            m = ev.get('message')
            if not isinstance(m, dict) or not isinstance(m.get('content'), list): continue
            for c in m['content']:
                if not isinstance(c, dict): continue
                if c.get('type') == 'tool_use' and c.get('name') == 'Bash': uses[c['id']] = c['input'].get('command', '')
                if c.get('type') == 'tool_result':
                    t = c.get('content'); res[c.get('tool_use_id')] = t if isinstance(t, str) else json.dumps(t)
        a = agg[arm]; a[0] += 1
        for i, cmd in uses.items():
            a[1] += 1
            if FILE.search(cmd): a[2] += 1
            if re.search(r'requires approval|was blocked|haven.t granted|Permission to use', res.get(i, '')): a[3] += 1
    print(exp_glob.split('/')[1], '/', exp_glob.split('/')[3])
    for arm, (n, b, f, den) in sorted(agg.items()):
        print(f'  {arm:18} runs={n:2}  bash/run={b/n:5.1f}  file-cmds/run={f/n:4.1f}  denied/run={den/n:4.1f}')
