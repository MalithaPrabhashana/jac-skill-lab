#!/usr/bin/env python3
"""How builders used given docs pages: whole page, slices (which lines), or grep (which words). Usage: tools/page_usage.py by-and-sem modules-layers ..."""
import json, re, glob, os, sys, collections
pages = sys.argv[1:]
use = {p: collections.Counter() for p in pages}; greps = {p: collections.Counter() for p in pages}; slices = {p: [] for p in pages}; nb = {p: set() for p in pages}
for s in glob.glob('runs/*/*/stream*.jsonl'):
    if 'stopped' in s or 'fetched-github' in s: continue
    for l in open(s, errors='replace'):
        if '"tool_use"' not in l: continue
        try: x = json.loads(l)
        except Exception: continue
        if x.get('type') != 'assistant': continue
        for b in x['message']['content']:
            if b.get('type') != 'tool_use': continue
            c = json.dumps(b['input'])
            for seg in re.split(r';|&&|\\n', c):
                for p in pages:
                    if not re.search(r'docs\s+(language/)?' + re.escape(p) + r'\b|' + re.escape(p) + r'\.md', seg): continue
                    nb[p].add(os.path.dirname(s))
                    m = re.search(r"sed -n '?(\d+),(\d+)p", seg)
                    if re.search(r'\|\s*grep', seg) or re.search(r'grep[^|]*' + re.escape(p), seg):
                        use[p]['grep'] += 1
                        for g in re.findall(r"grep[^'\"]*['\"]([^'\"]{2,60})['\"]", seg): greps[p][g.lower()] += 1
                    elif m: use[p]['slice'] += 1; slices[p].append((int(m.group(1)), int(m.group(2))))
                    elif re.search(r'\|\s*head', seg):
                        use[p]['head'] += 1; h = re.search(r'head -n? ?(\d+)', seg); slices[p].append((1, int(h.group(1)) if h else 10))
                    elif re.search(r'\|\s*tail', seg): use[p]['tail'] += 1
                    elif '>' in seg.split(p, 1)[1][:40]: use[p]['saved'] += 1
                    else: use[p]['whole'] += 1
for p in pages:
    print(f'== {p}: {len(nb[p])} builds; {dict(use[p])}')
    if slices[p]:
        cov = collections.Counter()
        for a, b in slices[p]:
            for i in range(a, min(b, 2000) + 1, 50): cov[i // 100 * 100] += 1
        print('   slices by line band (start of band: count):', dict(sorted(cov.items())))
    print('   grep words:', greps[p].most_common(14))
