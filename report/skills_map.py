#!/usr/bin/env python3
"""Draws skills-map.html / skills-map.png: which skills and docs PR #302 touches, and how."""
# name: (added, removed, read_in_of_23, role, points_to)
S = {
 'writing-jac':                 (10, 32, 16, 'owner', 'owns: human_mode, the clean rules'),
 'starting-a-project':          (60, 79, 18, 'owner', 'owns: Wire the modules (new)'),
 'testing-and-formatting':      (12, 38, 7,  'edit',  '-> writing-jac'),
 'building-an-app':             (25, 60, 13, 'edit',  '-> writing-jac, Wire the modules'),
 'pages-and-components':        (21, 34, 10, 'edit',  '-> writing-jac, Wire the modules'),
 'language-models-and-agents':  (34, 39, 13, 'edit',  '+ OpenAI setup, sem placement'),
 'modelling-with-graphs':       (9, 15, 13,  'edit',  '+ delete, edge ends, ability impl'),
 'using-npm-packages':          (6, 36, 2,   'edit',  '-> docs npm'),
 'building-a-game':             (4, 16, 0,   'edit',  '-> Wire the modules'),
 'writing-a-plugin':            (6, 17, 0,   'edit',  '-> writing-jac, Wire the modules'),
 'resolving-diagnostics':       (3, 9, 0,    'edit',  '-> writing-jac'),
 'porting-from-python':         (5, 5, 0,    'edit',  'argparse fixed; -> writing-jac'),
 'porting-from-the-reference-design': (2, 2, 0, 'edit', '-> Wire the modules'),
 'adopting-a-repository':       (2, 4, 0,    'edit',  '-> writing-jac'),
 'using-python-packages':       (1, 3, 0,    'edit',  'one repeat removed'),
 'using-c-and-rust':            (0, 0, 0,    'none',  ''),
 'kernels-and-tensors':         (0, 0, 0,    'none',  ''),
 'memory-and-ownership':        (0, 0, 0,    'none',  ''),
 'designing-interfaces':        (0, 0, 0,    'none',  'new on main, not touched'),
}
COLS = [
 ('Read in almost every build', ['starting-a-project', 'writing-jac', 'testing-and-formatting']),
 ('Web apps, data and AI', ['building-an-app', 'pages-and-components', 'language-models-and-agents', 'modelling-with-graphs', 'using-npm-packages']),
 ('Other kinds of work', ['building-a-game', 'writing-a-plugin', 'resolving-diagnostics', 'porting-from-python', 'porting-from-the-reference-design', 'adopting-a-repository', 'using-python-packages']),
 ('Not touched', ['using-c-and-rust', 'kernels-and-tensors', 'memory-and-ownership', 'designing-interfaces']),
]
DOCS = [('docs npm', 'using-npm-packages'), ('docs installing', 'building-an-app'), ('docs apps/building', 'building-an-app'),
        ('docs apps/ui-bindings', 'pages-and-components'), ('docs human_mode', 'writing-jac'), ('start/primer', None)]
W, CW, X0, Y0, BH, GAP = 1260, 296, 24, 150, 80, 10
o = []
o.append(f'<text class="t" x="{X0}" y="44">What PR #302 changes in neojac\'s skills</text>')
o.append(f'<text class="st" x="{X0}" y="72">15 of 19 skills and one docs page. Each rule now lives in one skill; the others point to it.</text>')
# legend
lx = X0
for cls, label in (('owner', 'owner: now holds a shared rule'), ('edit', 'edited'), ('none', 'not touched')):
    o.append(f'<rect class="b {cls}" x="{lx}" y="90" width="18" height="14" rx="3"/><text class="lg" x="{lx+26}" y="102">{label}</text>'); lx += 26 + 8 * len(label) + 24
o.append(f'<rect x="{lx}" y="92" width="22" height="9" class="rm"/><text class="lg" x="{lx+30}" y="102">lines removed</text>'); lx += 150
o.append(f'<rect x="{lx}" y="92" width="22" height="9" class="ad"/><text class="lg" x="{lx+30}" y="102">lines added</text>')
pos = {}
for ci, (title, names) in enumerate(COLS):
    cx = X0 + ci * (CW + 16)
    o.append(f'<text class="ct" x="{cx}" y="{Y0-14}">{title}</text>')
    for i, n in enumerate(names):
        a, r, rd, role, note = S[n]; y = Y0 + i * (BH + GAP); pos[n] = (cx, y)
        o.append(f'<rect class="b {role}" x="{cx}" y="{y}" width="{CW}" height="{BH}" rx="7"/>')
        o.append(f'<text class="n{" star" if role == "owner" else ""}" x="{cx+12}" y="{y+21}">{n}</text>')
        if role != 'none':
            sc = 1.15; bx = cx + 12
            o.append(f'<rect class="rm" x="{bx}" y="{y+31}" width="{max(2, r*sc):.0f}" height="8" rx="2"/><rect class="ad" x="{bx+max(2, r*sc)+3:.0f}" y="{y+31}" width="{max(2, a*sc):.0f}" height="8" rx="2"/>')
            o.append(f'<text class="num" x="{cx+CW-12}" y="{y+39}" text-anchor="end">-{r} +{a}</text>')
        l1 = 'no change' if role == 'none' else (f'read in {rd} of 23 builds' if rd else 'not used by the test apps')
        o.append(f'<text class="s" x="{cx+12}" y="{y+56}">{l1}</text>')
        if note: o.append(f'<text class="s note2" x="{cx+12}" y="{y+71}">{note}</text>')
# docs row
DY = Y0 + 7 * (BH + GAP) + 40
o.append(f'<text class="ct" x="{X0}" y="{DY-14}">Docs pages the skills now point to (their text is unchanged; only the primer has an edit)</text>')
dw = (W - 2 * X0 - 5 * 12) / 6
for i, (d, src) in enumerate(DOCS):
    x = X0 + i * (dw + 12)
    o.append(f'<rect class="b doc" x="{x:.0f}" y="{DY}" width="{dw:.0f}" height="52" rx="7"/><text class="dn" x="{x+12:.0f}" y="{DY+22}">{d}</text>')
    o.append(f'<text class="s" x="{x+12:.0f}" y="{DY+40}">{("from " + src) if src else "the one docs edit"}</text>')
H = DY + 76
css = '''body{margin:0;background:#fff}text{font-family:"IBM Plex Sans",system-ui,sans-serif;fill:#191919}
.t{font-size:26px;font-weight:600}.st{font-size:15.5px;fill:#5f6368}.lg{font-size:13px;fill:#5f6368}
.ct{font:500 12.5px "IBM Plex Mono",monospace;letter-spacing:.06em;fill:#5f6368;text-transform:uppercase}
.b{stroke-width:1.6}.owner{fill:#eaf2fd;stroke:#257de0;stroke-width:2.2}.edit{fill:#fff;stroke:#f47230}.none{fill:#f4f4f2;stroke:#d6d7d3}.doc{fill:#fbfbfa;stroke:#9aa0a6;stroke-dasharray:4 3}
.n{font-size:14.5px;font-weight:600}.star{fill:#1c63b5}.s{font-size:11.5px;fill:#5f6368}.num{font:500 12px "IBM Plex Mono",monospace;fill:#5f6368}
.rm{fill:#e0594b}.ad{fill:#2e9e6b} .note2{fill:#1c63b5}.dn{font:500 12px "IBM Plex Mono",monospace;fill:#3c4043}.ar{fill:none;stroke:#9aa0a6;stroke-width:1.3;stroke-dasharray:4 3}'''
svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><defs><marker id="m" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0 L10 5 L0 10 z" fill="#9aa0a6"/></marker></defs>{"".join(o)}</svg>'
open('skills-map.html', 'w').write(f'<!DOCTYPE html><html><head><meta charset="utf-8"><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600&family=IBM+Plex+Mono:wght@500&display=swap"><style>{css}</style></head><body>{svg}</body></html>')
print(W, H)
