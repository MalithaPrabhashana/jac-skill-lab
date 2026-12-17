"""One-glance figure for neojac#318. Numbers from scores/pr-318-body.md."""
MAIN, PR, INK, MUTED, LINE = '#8e9aab', '#1c63b5', '#191919', '#5f6368', '#e3e3e0'
W, H = 1200, 720
o = []
def t(x, y, s, cls, a='start'): o.append(f'<text class="{cls}" x="{x}" y="{y}" text-anchor="{a}">{s}</text>')
def box(x, y, w, h): o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="#fafaf8" stroke="{LINE}"/>')
def dot(x, y, col, filled): o.append(f'<circle cx="{x}" cy="{y}" r="11" fill="{col if filled else "#fff"}" stroke="{col}" stroke-width="2.5"/>')
t(40, 50, 'neojac #318: docs for games, desktop apps and plugins, tested on 12 real builds', 'title')
steps = [('12', 'app builds'), ('12', 'builder interviews'), ('7', 'docs files changed'), ('old vs new', 'rebuilt, scored blind')]
x = 40
for i, (big, small) in enumerate(steps):
    box(x, 80, 250, 84); t(x + 125, 120, big, 'sbig', 'middle'); t(x + 125, 146, small, 'ssm', 'middle')
    if i < 3: o.append(f'<path d="M{x+256} 122 l18 0 m-7 -7 l7 7 l-7 7" stroke="{MUTED}" stroke-width="2" fill="none"/>')
    x += 290
o.append(f'<circle cx="48" cy="205" r="8" fill="{MAIN}"/>'); t(62, 210, 'old docs', 'lg')
o.append(f'<circle cx="148" cy="205" r="8" fill="{PR}"/>'); t(162, 210, 'this PR', 'lg')
t(250, 210, 'one dot or bar = one build, filled = yes', 'lg')
TW, TY, TH = 360, 230, 300
def tile(x, head, big, rows=None, bars=None):
    box(x, TY, TW, TH); t(x + 24, TY + 40, head, 'th'); t(x + 24, TY + 100, big, 'tbig')
    if rows:
        for i, (lab, col, hits, n) in enumerate(rows):
            yy = TY + 160 + i * 52; t(x + 24, yy + 6, lab, 'lg')
            for k in range(n): dot(x + 110 + k * 32, yy, col, k < hits)
    if bars:
        for i, (lab, col, v) in enumerate(bars):
            yy = TY + 135 + i * 34
            if lab: t(x + 24, yy + 13, lab, 'lg')
            o.append(f'<rect x="{x+110}" y="{yy+14}" width="{v*14}" height="20" rx="4" fill="{col}"/>')
            t(x + 118 + v * 14, yy + 30, str(v), 'lg')
tile(40, "Tool calls to find a plugin's contracts", '~14, ~11 → 3, 4',
     bars=[('', MAIN, 14), ('old docs', MAIN, 11), ('', PR, 3), ('this PR', PR, 4)])
tile(420, 'Desktop app keeps data in SQLite', '1/2 → 2/2', [('old docs', MAIN, 1, 2), ('this PR', PR, 2, 2)])
tile(800, 'Game uses with entry:__main__', '1/2 → 2/2', [('old docs', MAIN, 1, 2), ('this PR', PR, 2, 2)])
box(40, 550, 1120, 60)
t(64, 587, 'Blind code-quality score:', 'fl')
for xx, lab in ((300, 'game 100, 83 → 100, 67'), (560, 'desktop 88, 88 → 94, 81'), (830, 'plugins 81, 88 → 88, 88')): t(xx, 587, lab, 'fb')
t(1136, 587, 'level', 'fm', 'end')
box(40, 626, 1120, 60)
t(64, 663, 'Not better yet:', 'fl')
t(300, 663, 'game dev page, extra tool calls 4, 2 → 1, ~5', 'fb')
t(1136, 663, 'fix in the last commit, not rebuilt', 'fm', 'end')
css = f'''body{{margin:0;background:#fff}}text{{font-family:"IBM Plex Sans",system-ui,sans-serif;fill:{INK}}}
.title{{font-size:24px;font-weight:600}}.sbig{{font-size:26px;font-weight:700;fill:{PR}}}.ssm{{font-size:14px;fill:{MUTED}}}
.lg{{font-size:14px;fill:{MUTED}}}.th{{font-size:17px;font-weight:600}}.tbig{{font-size:34px;font-weight:700}}
.fl{{font-size:16px;font-weight:600}}.fb{{font-size:16px;font-weight:700}}.fm{{font-size:15px;fill:{MUTED}}}'''
s = "".join(o).replace('→', '&#8594;')
open('pr318-figure.html', 'w').write(f'<!DOCTYPE html><html><head><meta charset="utf-8"><style>{css}</style></head><body><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{s}</svg></body></html>')
print(W, H)
