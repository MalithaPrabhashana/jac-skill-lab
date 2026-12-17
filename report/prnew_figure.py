"""One-glance figure for the cycle-10 neojac PR. Numbers from scores/2026-12-18-measures.jsonl, blind10-scores.json and the interviews."""
OLD, B, C, INK, MUTED, LINE = '#8e9aab', '#7fa7d6', '#1c63b5', '#191919', '#5f6368', '#e3e3e0'
W, H = 1200, 760
o = []
def t(x, y, s, cls, a='start'): o.append(f'<text class="{cls}" x="{x}" y="{y}" text-anchor="{a}">{s}</text>')
def box(x, y, w, h): o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="#fafaf8" stroke="{LINE}"/>')
t(40, 50, 'neojac docs PR: 15 real builds on 0.6.15, old docs vs this branch', 'title')
steps = [('15', 'app builds (Opus + Haiku)'), ('14', 'builder interviews'), ('11', 'docs files changed'), ('blind', 'code-quality scoring')]
x = 40
for i, (big, small) in enumerate(steps):
    box(x, 80, 250, 84); t(x + 125, 120, big, 'sbig', 'middle'); t(x + 125, 146, small, 'ssm', 'middle')
    if i < 3: o.append(f'<path d="M{x+256} 122 l18 0 m-7 -7 l7 7 l-7 7" stroke="{MUTED}" stroke-width="2" fill="none"/>')
    x += 290
lx = 48
for col, lab in ((OLD, 'old docs (6 builds)'), (B, 'first fixes (6)'), (C, 'all fixes (3)')):
    o.append(f'<circle cx="{lx}" cy="205" r="8" fill="{col}"/>'); t(lx + 14, 210, lab, 'lg'); lx += 200
t(660, 210, 'one bar = one build', 'lg')
TW, TY, TH = 360, 230, 330
def tile(x, head, sub, bars, scale):
    box(x, TY, TW, TH); t(x + 24, TY + 36, head, 'th'); t(x + 24, TY + 60, sub, 'lg')
    for i, (col, v, lab) in enumerate(bars):
        yy = TY + 80 + i * 24
        o.append(f'<rect x="{x+24}" y="{yy}" width="{max(v*scale,3)}" height="17" rx="4" fill="{col}"/>')
        t(x + 32 + max(v*scale,3), yy + 14, lab, 'lg')
tile(40, "Check runs with E1146 (wire ahead)", 'Tripsplit builds, lower is better',
     [(OLD,4,'4'),(OLD,4,'4'),(OLD,5,'5'),(OLD,7,'7'),(B,2,'2'),(B,3,'3'),(B,5,'5'),(B,4,'4 *'),(C,1,'1'),(C,1,'1')], 30)
tile(420, 'Sign-in with an action name', "check runs with 'undefined', lower is better",
     [(OLD,1,'1'),(OLD,0,'0'),(OLD,2,'2'),(OLD,0,'0'),(B,0,'0'),(B,0,'0'),(B,0,'0'),(B,0,'0'),(C,0,'0'),(C,0,'0')], 60)
tile(800, 'Game keeps scores over a reload', "tool calls spent on it (builder's count)",
     [(OLD,45,'about 45, with a timer'),(B,12,'about 12, pagehide'),(C,4,'4, pagehide, first try')], 3.6)
box(40, 580, 1120, 60)
t(64, 617, 'Blind code-quality score:', 'fl')
for xx, lab in ((290, 'Opus 94, 97 / 89, 94 / 92'), (590, 'Haiku 83, 81 / 89, 78 / 69'), (890, 'game 81 / 81 / 62')): t(xx, 617, lab, 'fb')
box(40, 656, 1120, 60)
t(64, 693, 'Not better:', 'fl')
t(290, 693, 'E2373 (summary over 120 chars) every round; E2017 still about 1 per Haiku build', 'fb')
t(40, 745, '* plus 13 more in copies it made while bisecting a store crash (not docs)', 'fm')
css = f'''body{{margin:0;background:#fff}}text{{font-family:"IBM Plex Sans",system-ui,sans-serif;fill:{INK}}}
.title{{font-size:24px;font-weight:600}}.sbig{{font-size:26px;font-weight:700;fill:{C}}}.ssm{{font-size:14px;fill:{MUTED}}}
.lg{{font-size:14px;fill:{MUTED}}}.th{{font-size:17px;font-weight:600}}
.fl{{font-size:16px;font-weight:600}}.fb{{font-size:15px;font-weight:700}}.fm{{font-size:13px;fill:{MUTED}}}'''
open('prnew-figure.html', 'w').write(f'<!DOCTYPE html><html><head><meta charset="utf-8"><style>{css}</style></head><body><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{"".join(o)}</svg></body></html>')
print(W, H)
