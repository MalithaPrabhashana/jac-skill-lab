"""One-glance figure for neojac#307. Numbers from scores/pr-pages-body.md."""
MAIN, PR, INK, MUTED, LINE = '#8e9aab', '#1c63b5', '#191919', '#5f6368', '#e3e3e0'
W, H = 1200, 640
o = []
def t(x, y, s, cls, a='start'): o.append(f'<text class="{cls}" x="{x}" y="{y}" text-anchor="{a}">{s}</text>')
def box(x, y, w, h): o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="#fafaf8" stroke="{LINE}"/>')
def dot(x, y, col, filled): o.append(f'<circle cx="{x}" cy="{y}" r="11" fill="{col if filled else "#fff"}" stroke="{col}" stroke-width="2.5"/>')
t(40, 50, 'neojac #307: docs for AI code, tested on 42 real builds', 'title')
# method strip
steps = [('42', 'app builds'), ('26', 'builder interviews'), ('26', 'docs files changed'), ('main vs PR', 'rebuilt, scored blind')]
x = 40
for i, (big, small) in enumerate(steps):
    box(x, 80, 250, 84); t(x + 125, 120, big, 'sbig', 'middle'); t(x + 125, 146, small, 'ssm', 'middle')
    if i < 3: o.append(f'<path d="M{x+256} 122 l18 0 m-7 -7 l7 7 l-7 7" stroke="{MUTED}" stroke-width="2" fill="none"/>')
    x += 290
# legend
o.append(f'<circle cx="48" cy="205" r="8" fill="{MAIN}"/>'); t(62, 210, 'main', 'lg')
o.append(f'<circle cx="128" cy="205" r="8" fill="{PR}"/>'); t(142, 210, 'this PR', 'lg')
t(230, 210, 'one dot = one build, filled = yes', 'lg')
# tiles
TW, TY, TH = 360, 230, 300
def tile(x, head, big, rows=None, bars=False):
    box(x, TY, TW, TH); t(x + 24, TY + 40, head, 'th'); t(x + 24, TY + 100, big, 'tbig')
    if rows:
        for i, (lab, col, hits, n) in enumerate(rows):
            yy = TY + 160 + i * 52; t(x + 24, yy + 6, lab, 'lg')
            for k in range(n): dot(x + 110 + k * 32, yy, col, k < hits)
    if bars:
        sx = lambda kb: x + 24 + kb * 6.2
        o.append(f'<rect x="{x+24}" y="{TY+140}" width="{48*6.2}" height="22" rx="4" fill="{MAIN}"/>')
        for i, kb in enumerate((20, 19, 16)):
            o.append(f'<rect x="{x+24}" y="{TY+180+i*28}" width="{kb*6.2}" height="20" rx="4" fill="{PR}"/>')
        lx = sx(30); o.append(f'<line x1="{lx}" y1="{TY+128}" x2="{lx}" y2="{TY+270}" stroke="#e0594b" stroke-width="2" stroke-dasharray="5 4"/>')
        t(lx + 6, TY + 285, 'agent reads ~30 KB', 'red')
tile(40, 'Hit error E1482', '6/6 → 0/4', [('main', MAIN, 6, 6), ('this PR', PR, 0, 4)])
tile(420, 'Tested AI without a model', '1/2 → 2/2', [('main', MAIN, 1, 2), ('this PR', PR, 2, 2)])
tile(800, 'AI page fits in one read', '48 KB → 3 pages', bars=True)
# footer
box(40, 550, 1120, 60)
t(64, 587, 'Blind code-quality score:', 'fl'); t(300, 587, '94 → 95,  95 → 94', 'fb'); t(500, 587, 'level (already high after #302)', 'fm')
css = f'''body{{margin:0;background:#fff}}text{{font-family:"IBM Plex Sans",system-ui,sans-serif;fill:{INK}}}
.title{{font-size:24px;font-weight:600}}.sbig{{font-size:26px;font-weight:700;fill:{PR}}}.ssm{{font-size:14px;fill:{MUTED}}}
.lg{{font-size:14px;fill:{MUTED}}}.th{{font-size:17px;font-weight:600}}.tbig{{font-size:38px;font-weight:700}}
.red{{font-size:12.5px;fill:#c2412f}}.fl{{font-size:16px;font-weight:600}}.fb{{font-size:16px;font-weight:700}}.fm{{font-size:15px;fill:{MUTED}}}'''
s = "".join(o).replace('→', '&#8594;')
open('pr307-figure.html', 'w').write(f'<!DOCTYPE html><html><head><meta charset="utf-8"><style>{css}</style></head><body><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{s}</svg></body></html>')
print(W, H)
