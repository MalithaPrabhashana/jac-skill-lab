#!/usr/bin/env python3
"""Journey map: which skills and docs pages each test app exercised, which PRs changed them, and what is still uncovered.
Data: ../scores/journey-data.json (tools/journey_data.py) plus the tables below. Re-run with tools/update_journey_map.sh."""
import json
D = json.load(open('../scores/journey-data.json'))

# Test apps, in the order they joined the journey: (name in the request, kind)
APPS = [('StudyGraph', 'web + AI'), ('Larder', 'web + AI'), ('Planboard', 'command line'), ('Plotkeeper', 'AI agent'), ('Moodlog', 'npm pages'), ('Focusdesk', 'desktop'), ('Receiptbox', 'AI + files'), ('Tidepool', 'game'), ('Shelfnote', 'desktop windows'), ('plugins', 'two plugins'), ('Tripsplit', 'web, shared data')]

# Pull requests: (number, state, {skill or docs page: 'changed' | 'pointed'})
P302 = ['writing-jac', 'starting-a-project', 'testing-and-formatting', 'building-an-app', 'pages-and-components', 'language-models-and-agents',
        'modelling-with-graphs', 'using-npm-packages', 'building-a-game', 'writing-a-plugin', 'resolving-diagnostics', 'porting-from-python',
        'porting-from-the-reference-design', 'adopting-a-repository', 'using-python-packages']
P307 = ['language/by-and-sem', 'language/llm', 'language/by-answerers', 'language/decorators', 'language/modules-layers', 'language/modules-wiring',
        'language/edges', 'language/edge-references', 'language/variables', 'apps/files', 'apps/building']
PRS = [('#281', 'merged', {'building-an-app': 'changed', 'pages-and-components': 'changed'}),
       ('#302', 'merged', {**{k: 'changed' for k in P302}, 'start/primer': 'changed',
                              'interop/npm': 'pointed', 'apps/installing': 'pointed', 'apps/building': 'pointed', 'apps/ui-bindings': 'pointed', 'toolchain/lint': 'pointed'}),
       ('#307', 'merged', {**{k: 'changed' for k in P307}, 'language-models-and-agents': 'changed'}),
       ('#318', 'merged', {'writing-a-plugin': 'changed', 'building-a-game': 'changed', 'pages-and-components': 'changed', 'building-an-app': 'changed', 'apps/hosts': 'changed', 'apps/plugins': 'changed', 'toolchain/browse': 'changed'}),
       ('#331', 'in review', {k: 'changed' for k in ['building-a-game', 'pages-and-components', 'starting-a-project', 'writing-jac', 'apps/files', 'apps/hosts', 'apps/index', 'apps/pages', 'language/llm', 'language/modules-wiring', 'start/coming-from-python']})]

TIMELINE = [('12-12', 'StudyGraph builds'), ('12-14', '#281 merged: typed edges'), ('12-14', '3 new app types scouted'), ('12-15', '#302 merged: unified skills'), ('12-16', '#307 merged: docs pages'), ('12-16', 'reserved words: not shipped'), ('12-17', '#318 merged: game, desktop, plugins'), ('12-18', '#331 in review: Tripsplit, Haiku'), ('next', 'new apps for the gaps')]

SKILL_GROUPS = [('Read in almost every build', ['writing-jac', 'starting-a-project', 'testing-and-formatting', 'resolving-diagnostics']),
                ('Apps, data and AI', ['building-an-app', 'pages-and-components', 'modelling-with-graphs', 'language-models-and-agents', 'designing-interfaces']),
                ('Other languages and packages', ['using-npm-packages', 'using-python-packages', 'using-c-and-rust', 'porting-from-python', 'porting-from-the-reference-design', 'adopting-a-repository']),
                ('Other kinds of program', ['building-a-game', 'writing-a-plugin', 'memory-and-ownership', 'kernels-and-tensors'])]
DOC_GROUPS = [('Changed by a PR', ['start/primer', 'language/by-and-sem', 'language/llm', 'language/by-answerers', 'language/decorators',
                                   'language/modules-layers', 'language/modules-wiring', 'language/edges', 'language/edge-references', 'apps/files',
                                   'apps/hosts', 'apps/plugins', 'toolchain/browse', 'apps/pages', 'apps/index', 'start/coming-from-python']),
              ('The skills now point here (#302)', ['interop/npm', 'apps/installing', 'apps/building', 'apps/ui-bindings', 'toolchain/lint']),
              ('Read most, not changed yet', ['reference/jac-toml', 'apps/crossings', 'apps/data', 'library/datetime', 'language/exceptions', 'toolchain/projects'])]

NEXT = {'using-npm-packages': 'more npm-heavy pages', 'writing-a-plugin': 'a UI binding plugin',
        'using-python-packages': 'an app using a PyPI package', 'porting-from-python': 'port a small Python CLI', 'porting-from-the-reference-design': 'port a jaclang app',
        'adopting-a-repository': 'adopt an existing repo', 'using-c-and-rust': 'an app calling a C library', 'memory-and-ownership': 'a performance-heavy program',
        'kernels-and-tensors': 'out of scope for now', 'designing-interfaces': 'a design-heavy web page', 'resolving-diagnostics': 'covered indirectly'}

builds = D['builds']
X0, NAMEW, CELL, PRW, RH = 24, 300, 104, 90, 30
xs_app = [X0 + NAMEW + i * CELL for i in range(len(APPS))]
xs_pr = [xs_app[-1] + CELL + 18 + i * PRW for i in range(len(PRS))]
xstat = xs_pr[-1] + PRW + 18
W = xstat + 380
o = []
o.append(f'<text class="t" x="{X0}" y="42">The journey: which skills and docs pages we have tested and changed</text>')
o.append(f'<text class="st" x="{X0}" y="68">Each test app exercises some of them; each PR changes some. The gaps show which app to build next.</text>')
tx = X0
STEP = min(266, (W - 2 * X0 - 160) // max(len(TIMELINE) - 1, 1))
for i, (d, t) in enumerate(TIMELINE):
    if i < len(TIMELINE) - 1: o.append(f'<line x1="{tx+6}" y1="96" x2="{tx+STEP+6}" y2="96" class="tl"/>')
    o.append(f'<circle cx="{tx+6}" cy="96" r="6" class="{"dotn" if d == "next" else "dot"}"/><text class="td" x="{tx}" y="120">{d}</text><text class="tt" x="{tx}" y="138">{t}</text>')
    tx += STEP


def header(y):
    o.append(f'<text class="hs" x="{xs_app[0]}" y="{y}">TEST APPS: how many of each app\'s builds read it</text><text class="hs" x="{xs_pr[0]}" y="{y}">PULL REQUESTS</text>')
    for (a, kind), x in zip(APPS, xs_app):
        o.append(f'<text class="h" x="{x+CELL/2-4}" y="{y+18}" text-anchor="middle">{a}</text><text class="hs" x="{x+CELL/2-4}" y="{y+34}" text-anchor="middle">{kind}</text><text class="hs" x="{x+CELL/2-4}" y="{y+48}" text-anchor="middle">{builds.get(a, 0)} builds</text>')
    for (p, st, _), x in zip(PRS, xs_pr):
        o.append(f'<text class="h" x="{x+PRW/2-4}" y="{y+18}" text-anchor="middle">PR {p}</text><text class="hs" x="{x+PRW/2-4}" y="{y+34}" text-anchor="middle">{st}</text>')
    o.append(f'<text class="h" x="{xstat}" y="{y+18}">Status</text><text class="hs" x="{xstat}" y="{y+34}">proven = read by builds in a before-and-after test</text><text class="hs" x="{xstat}" y="{y+48}">-> the app that would cover it next</text>')
    return y + 62


def band(y, title, sub, cls):
    o.append(f'<rect class="{cls}" x="{X0-8}" y="{y}" width="{W-2*X0+16}" height="44" rx="8"/>')
    o.append(f'<text class="bt" x="{X0+6}" y="{y+28}">{title}</text><text class="bs" x="{X0+6+13*len(title)}" y="{y+28}">{sub}</text>')
    return y + 58


def rows(y, groups, reads, proof, kind):
    for g, names in groups:
        o.append(f'<text class="g" x="{X0}" y="{y+18}">{g}</text>'); y += 26
        for k in names:
            r = reads.get(k, {}); tested = any(r.values())
            o.append(f'<line x1="{X0}" y1="{y+RH-2}" x2="{W-24}" y2="{y+RH-2}" class="rule"/>')
            o.append(f'<text class="n" x="{X0+8}" y="{y+19}">{k}</text>')
            for (a, _), x in zip(APPS, xs_app):
                n, b = r.get(a, 0), builds.get(a, 0); f = n / b if b else 0
                cls = 'c3' if f >= .66 else 'c2' if f >= .33 else 'c1' if n else 'c0'
                o.append(f'<rect class="{cls}" x="{x}" y="{y+3}" width="{CELL-8}" height="{RH-8}" rx="4"/>')
                if n: o.append(f'<text class="cn" x="{x+(CELL-8)/2}" y="{y+19}" text-anchor="middle">{n}/{b}</text>')
            how = None
            for (p, st, ch), x in zip(PRS, xs_pr):
                h = ch.get(k)
                if h == 'changed':
                    how = how or 'changed'
                    o.append(f'<rect class="{"prm" if st == "merged" else "prr"}" x="{x}" y="{y+3}" width="{PRW-8}" height="{RH-8}" rx="4"/><text class="cp" x="{x+(PRW-8)/2}" y="{y+19}" text-anchor="middle">changed</text>')
                elif h == 'pointed':
                    how = how or 'pointed'
                    o.append(f'<rect class="ptd" x="{x}" y="{y+3}" width="{PRW-8}" height="{RH-8}" rx="4"/><text class="cpt" x="{x+(PRW-8)/2}" y="{y+19}" text-anchor="middle">pointed to</text>')
                else:
                    o.append(f'<rect class="c0" x="{x}" y="{y+3}" width="{PRW-8}" height="{RH-8}" rx="4"/>')
            pr = proof.get(k, 0); total = sum(r.values())
            if how == 'changed' and pr >= 3: st, cls = f'changed, proven ({pr} builds)', 'sp'
            elif how == 'changed' and pr: st, cls = f'changed, tested lightly ({pr} build{"s" if pr > 1 else ""})', 'sl'
            elif how == 'changed': st, cls = 'changed, not tested', 'sc'
            elif how == 'pointed': st, cls = f'skills point here; read in {pr} test build{"s" if pr != 1 else ""}', 'sl' if pr else 'sc'
            elif tested and kind == 'docs': st, cls = f'read in {total} builds, unchanged -> review next', 'sr'
            elif tested: st, cls = 'tested, no change needed', 'sp'
            else: st, cls = 'not covered yet', 'sg'
            nxt = NEXT.get(k, '') if kind == 'skills' and not (how == 'changed' and pr >= 3) and not (tested and not how) else ''
            o.append(f'<rect class="{cls}" x="{xstat}" y="{y+5}" width="12" height="12" rx="3"/><text class="s" x="{xstat+20}" y="{y+16}">{st}{(" -> " + nxt) if nxt else ""}</text>')
            y += RH
        y += 8
    return y


y = 172
y = band(y, 'SKILLS', 'loaded in full by an agent, so every line is read in every build that uses the skill', 'bandk')
y = header(y)
y = rows(y, SKILL_GROUPS, D['reads'], D.get('proof', {}), 'skills')
y += 18
y = band(y, 'DOCS PAGES', 'opened only when an agent decides to look something up', 'bandd')
y = header(y)
y = rows(y, DOC_GROUPS, D.get('docs', {}), D.get('docs_proof', {}), 'docs')
y += 10
o.append(f'<text class="lg" x="{X0}" y="{y+14}">Cell: how many of that app\'s builds read it.</text>')
lx = X0 + 300
for cls, t in (('c3', 'most builds'), ('c2', 'some'), ('c1', 'a few'), ('c0', 'none')):
    o.append(f'<rect class="{cls}" x="{lx}" y="{y+3}" width="22" height="14" rx="3"/><text class="lg" x="{lx+28}" y="{y+14}">{t}</text>'); lx += 40 + 8 * len(t)
lx += 16
for cls, t in (('sp', 'proven'), ('sl', 'tested lightly'), ('sc', 'changed, not tested'), ('sr', 'read, unchanged'), ('sg', 'not covered')):
    o.append(f'<rect class="{cls}" x="{lx}" y="{y+4}" width="12" height="12" rx="3"/><text class="lg" x="{lx+18}" y="{y+14}">{t}</text>'); lx += 34 + 8 * len(t)
H = y + 40
css = '''body{margin:0;background:#fff}text{font-family:"IBM Plex Sans",system-ui,sans-serif;fill:#191919}
.t{font-size:25px;font-weight:600}.st{font-size:15px;fill:#5f6368}.td{font:500 12px "IBM Plex Mono",monospace;fill:#5f6368}.tt{font-size:13px}
.dot{fill:#257de0}.dotn{fill:#fff;stroke:#257de0;stroke-width:2;stroke-dasharray:3 2}.tl{stroke:#c8d6ea;stroke-width:2}
.bandk{fill:#1c63b5}.bandd{fill:#5c6670}.bt{font-size:18px;font-weight:700;fill:#fff;letter-spacing:.08em}.bs{font-size:13.5px;fill:#e8eef7}
.h{font-size:13.5px;font-weight:600}.hs{font-size:11px;fill:#5f6368}.g{font:500 11.5px "IBM Plex Mono",monospace;letter-spacing:.06em;fill:#5f6368;text-transform:uppercase}
.n{font:500 12.5px "IBM Plex Mono",monospace}.rule{stroke:#eeeeec}.cn{font:500 11px "IBM Plex Mono",monospace;fill:#fff}.cp{font-size:11px;font-weight:600;fill:#fff}
.c3{fill:#1c63b5}.c2{fill:#5b95d6}.c1{fill:#a9c6ea}.c0{fill:#f2f2f0}.prm{fill:#2e9e6b}.prr{fill:#f47230}.ptd{fill:#fff;stroke:#f47230;stroke-width:1.5;stroke-dasharray:4 2}.cpt{font-size:11px;font-weight:600;fill:#c2551d}
.sp{fill:#2e9e6b}.sl{fill:#9fd4b8}.sc{fill:#f2b23c}.sr{fill:#9aa7b8}.sg{fill:#e0594b}.s{font-size:12px;fill:#3c4043}.lg{font-size:12px;fill:#5f6368}'''
svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{"".join(o)}</svg>'
open('journey-map.html', 'w').write(f'<!DOCTYPE html><html><head><meta charset="utf-8"><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600;700&family=IBM+Plex+Mono:wght@500&display=swap"><style>{css}</style></head><body>{svg}</body></html>')
open('journey-map.svg', 'w').write(svg)
print(W, H)
