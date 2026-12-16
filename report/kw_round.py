"""Diagram of the rule-8 keyword round, for Malitha."""
INK, MUTED, BLUE, GREY, RED, GREEN, AMBER = '#191919', '#5f6368', '#1c63b5', '#8e9aab', '#e0594b', '#2e9e6b', '#f2b23c'
o = []
def t(x, y, s, c, a='start'): o.append(f'<text class="{c}" x="{x}" y="{y}" text-anchor="{a}">{s}</text>')
def box(x, y, w, h, stroke='#e3e3e0', fill='#fafaf8', dash=''): o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="{fill}" stroke="{stroke}" stroke-width="2" {dash}/>')
def arrow(x1, x2, y): o.append(f'<path d="M{x1} {y} L{x2} {y} m-8 -7 l8 7 l-8 7" stroke="{MUTED}" stroke-width="2" fill="none"/>')
t(40, 48, 'The rule-8 round: where each step came from', 'title')
# step boxes
S = [(40, 'done', '1. Builds on main', ['75 app builds we already had', '(after #302, 15-16 Dec)']),
     (330, 'done', '2. Read their logs', ['entry in 19 builds', 'here in 11, own in 5']),
     (620, 'skipped', '3. Interviews', ['not done for this one', '(only the "number" case', 'came from an interview)']),
     (910, 'done', '4. Edit rule 8', ['entry, here, own first', '+ number is not a type'])]
for x, st, head, lines in S:
    box(x, 80, 260, 150, stroke=(AMBER if st == 'skipped' else '#e3e3e0'), dash=('stroke-dasharray="6 5"' if st == 'skipped' else ''))
    t(x + 20, 114, head, 'h'); [t(x + 20, 146 + i * 24, l, 'b') for i, l in enumerate(lines)]
    tag = 'skipped' if st == 'skipped' else 'done'
    t(x + 240, 114, tag, 'skip' if st == 'skipped' else 'ok', 'end')
for x in (300, 590, 880): arrow(x + 2, x + 28, 155)
# step 5
o.append(f'<path d="M1040 232 L1040 262" stroke="{MUTED}" stroke-width="2"/><path d="M1033 254 l7 8 l7 -8" stroke="{MUTED}" stroke-width="2" fill="none"/>')
box(40, 270, 1130, 330, stroke=BLUE, fill='#f5f9ff')
t(60, 306, '5. Proof round, now: the same apps built twice, same night', 'h')
t(60, 332, 'one square = one build;  red = hit a reserved-word error', 'sm')
apps = [('Larder', 'web app + AI: pantry, recipes, meal plan', 'done', [['own'], ['entry'], ['by', 'match']], [['entry', 'switch'], [], ['entry', 'own']]),
        ('Planboard', 'command line: plans, people, schedule', 'running', None, None)]
y = 372
for name, what, st, main, kw in apps:
    t(60, y + 28, name, 'h'); t(60, y + 52, what, 'sm')
    for col, (label, res) in enumerate((('skills from main', main), ('edited skills', kw))):
        x = 420 + col * 380
        t(x, y + 4, label, 'lab')
        for i in range(3):
            bx = x + i * 118
            if res is None:
                o.append(f'<rect x="{bx}" y="{y+16}" width="106" height="62" rx="8" fill="#fff" stroke="{GREY}" stroke-dasharray="5 4"/>'); t(bx + 53, y + 52, 'building', 'sm', 'middle')
            else:
                hit = bool(res[i])
                o.append(f'<rect x="{bx}" y="{y+16}" width="106" height="62" rx="8" fill="{RED if hit else GREEN}"/>')
                t(bx + 53, y + 44, ', '.join(res[i]) if hit else 'none', 'w', 'middle'); t(bx + 53, y + 66, f'build {i+1}', 'ws', 'middle')
    y += 110
box(40, 620, 1130, 60, stroke='#e3e3e0')
t(60, 656, 'Next: if the edited skills still give entry/here/own, interview those builders (step 3) before changing anything else.', 'b')
css = f'''body{{margin:0;background:#fff}}text{{font-family:"IBM Plex Sans",system-ui,sans-serif;fill:{INK}}}
.title{{font-size:24px;font-weight:600}}.h{{font-size:17px;font-weight:600}}.b{{font-size:15px;fill:#3c4043}}.sm{{font-size:13.5px;fill:{MUTED}}}
.lab{{font-size:14px;font-weight:600;fill:{BLUE}}}.w{{font-size:15px;font-weight:600;fill:#fff}}.ws{{font-size:12px;fill:#fff}}
.ok{{font-size:13px;font-weight:600;fill:{GREEN}}}.skip{{font-size:13px;font-weight:600;fill:#b7791f}}'''
W, H = 1210, 700
open('kw-round.html', 'w').write(f'<!DOCTYPE html><html><head><meta charset="utf-8"><style>{css}</style></head><body><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{"".join(o)}</svg></body></html>')
print(W, H)
