#!/usr/bin/env python3
"""For the journey map: per skill, per test app, how many builds read it (any way: `neojac skills X`, a saved copy, or the SKILL.md file).
Writes scores/journey-data.json. Re-run after new builds."""
import json, re, glob, os, collections
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SK = sorted(os.listdir('~/Work/Jaseci/neojac-public-wt-c07/docs/skills'))
DOCROOT = '~/Work/Jaseci/neojac-public-wt-c07/docs'
PAGES = {}
for r_, ds_, fs_ in os.walk(DOCROOT):
    if '/skills' in r_: continue
    for f_ in fs_:
        if f_.endswith('.md'):
            rel = os.path.relpath(os.path.join(r_, f_), DOCROOT)[:-3]
            PAGES.setdefault(rel, rel); PAGES.setdefault(rel.split('/')[-1], rel)
APP = {'StudyGraph': 'StudyGraph', 'Planboard': 'Planboard', 'Plotkeeper': 'Plotkeeper', 'Larder': 'Larder', 'Moodlog': 'Moodlog', 'Focusdesk': 'Focusdesk', 'Receiptbox': 'Receiptbox', 'Tidepool': 'Tidepool', 'Shelfnote': 'Shelfnote', 'plugins': 'plugins', 'Tripsplit': 'Tripsplit'}
reads = collections.defaultdict(lambda: collections.defaultdict(int)); builds = collections.Counter(); seen = set()
proof = collections.defaultdict(int)  # reads in the before-and-after rounds (#302: 12-15, #307: 12-16, #318: 12-17, #331: 12-18), both arms
dreads = collections.defaultdict(lambda: collections.defaultdict(int)); dproof = collections.defaultdict(int)
for s in sorted(glob.glob(f'{ROOT}/runs/*/*/stream.jsonl')):
    d = os.path.dirname(s)
    if 'stopped' in d or 'fetched-github' in d or d.endswith('c10b/tripsplith1') or not os.path.exists(d + '/request.txt'): continue
    first = open(d + '/request.txt').readline()
    app = next((a for a in APP if a in first), None)
    if not app: continue
    builds[app] += 1
    cmds = []
    for f in [s] + glob.glob(d + '/stream_resume*.jsonl'):
        for l in open(f, errors='replace'):
            if '"tool_use"' not in l: continue
            try: x = json.loads(l)
            except Exception: continue
            if x.get('type') != 'assistant': continue
            for b in x['message']['content']:
                if b.get('type') == 'tool_use': cmds.append(json.dumps(b['input']))
    text = '\n'.join(cmds)
    hit = set()
    for k in SK:
        if re.search(r'skills\s+' + re.escape(k) + r'\b', text) or re.search(re.escape(k) + r'(/|\*|\.md)|skill_' + re.escape(k), text) or re.search(r'for \w+ in [^;]*\b' + re.escape(k) + r'\b[^;]*; do[^;]*skills', text):
            hit.add(k)
    dhit = set()
    for m in re.finditer(r'(?:neojac|\$\{?\w+\}?)\s+docs\s+([A-Za-z][\w/.-]*)', text):
        if m.group(1) in PAGES: dhit.add(PAGES[m.group(1)])
    for m in re.finditer(r'docs/([a-z][\w/-]*)\.md', text):
        if m.group(1) in PAGES and not m.group(1).startswith('skills'): dhit.add(PAGES[m.group(1)])
    for k in dhit:
        dreads[k][app] += 1
        if any(f'/runs/2026-12-{n}-' in d for n in (15, 16, 17, 18)): dproof[k] += 1
    for k in hit:
        reads[k][app] += 1
        if any(f'/runs/2026-12-{n}-' in d for n in (15, 16, 17, 18)): proof[k] += 1
json.dump({'skills': SK, 'apps': list(APP), 'builds': builds, 'reads': {k: dict(v) for k, v in reads.items()}, 'proof': dict(proof), 'docs': {k: dict(v) for k, v in dreads.items()}, 'docs_proof': dict(dproof)}, open(f'{ROOT}/scores/journey-data.json', 'w'), indent=1)
print('builds per app:', dict(builds))
for k in SK: print(f'{k:36}', {a: reads[k].get(a, 0) for a in APP})
