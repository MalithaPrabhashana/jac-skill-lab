#!/usr/bin/env python3
"""Which skills and docs pages each build read, and how: full, sliced (head/sed/tail), or grepped. Bytes received per page.
Usage: tools/read_usage.py > scores/read-usage.tsv   (prints a summary to stderr)"""
import json, re, glob, os, sys, collections
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
streams = sorted(set(glob.glob(f'{ROOT}/runs/2026-12-1[34]-*/*/stream.jsonl')) - set(glob.glob(f'{ROOT}/runs/*stopped*/*/stream.jsonl')))
CMD = re.compile(r'(?:neojac|\$\{?\w+\}?)\s+(skills|docs)\s+([A-Za-z][\w/.-]*)')
rows = []
for s in streams:
    build = os.path.relpath(os.path.dirname(s), f'{ROOT}/runs')
    ver = '0.6.7' if '2026-12-13' in build else '0.6.11'
    uses = {}
    for l in open(s):
        try: d = json.loads(l)
        except Exception: continue
        if d.get('type') == 'assistant':
            for b in d['message']['content']:
                if b.get('type') == 'tool_use' and b['name'] == 'Bash':
                    c = b['input'].get('command', '')
                    for seg in re.split(r';|&&|\n', c):
                        m = CMD.search(seg)
                        if not m: continue
                        kind, page = m.group(1), m.group(2)
                        if page in ('search', 'section', '--path', 'install', 'list') or page.startswith('-'): continue
                        how = 'grep' if re.search(r'\|\s*grep', seg) else 'slice' if re.search(r'\|\s*(head|sed|tail)', seg) else 'saved' if '>' in seg.split(page, 1)[1][:40] else 'full'
                        uses.setdefault(b['id'], []).append((kind, page, how))
        elif d.get('type') == 'user' and isinstance(d.get('message', {}).get('content'), list):
            for b in d['message']['content']:
                if b.get('type') == 'tool_result' and b['tool_use_id'] in uses:
                    t = b['content'] if isinstance(b['content'], str) else json.dumps(b['content'])
                    n = len(uses[b['tool_use_id']])
                    for kind, page, how in uses[b['tool_use_id']]:
                        rows.append((build, ver, kind, page, how, len(t) // n))
print('build\tversion\tkind\tpage\thow\tbytes')
for r in rows: print('\t'.join(map(str, r)))
agg = collections.defaultdict(lambda: [set(), collections.Counter(), 0])
for build, ver, kind, page, how, n in rows:
    if ver != '0.6.11': continue
    k = f'{kind} {page}'; agg[k][0].add(build); agg[k][1][how] += 1; agg[k][2] += n
nb = len({r[0] for r in rows if r[1] == '0.6.11'})
print(f'# {nb} builds on 0.6.11', file=sys.stderr)
for k, (bs, hows, n) in sorted(agg.items(), key=lambda x: -len(x[1][0]))[:60]:
    print(f'{len(bs):3}/{nb}  {k:45} {dict(hows)}  {n//max(1,len(bs)):7} bytes/build', file=sys.stderr)
