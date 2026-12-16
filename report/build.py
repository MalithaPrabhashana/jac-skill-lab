#!/usr/bin/env python3
"""Builds report/index.html for the idiom experiment. Numbers come from scores/2026-12-14-interview-method-record.md.
Set ARM_C / CONTROL2 below once the neutral-example builds are scored; None shows the section as still running."""
import html, os

HERE = os.path.dirname(os.path.abspath(__file__))

# name, released (a), with changes (b)
METRICS = [
    ("Named edge types", "in the data model, higher is better", [2, 2, 2], [6, 9, 6], 12),
    ("Connections on a named edge", "places the code links two things with a typed edge", [3, 3, 3], [7, 15, 8], 20),
    ("Plain links between data", "untyped links, lower is better", [8, 7, 8], [2, 2, 2], 12),
]
# Neutral-example run: dict(edges=[..], typed=[..], plain=[..]) and control dict with one value each, or None
ARM_C = dict(edges=[7, 7, 7], typed=[12, 12, 9], plain=[0, 2, 2])
CONTROL2 = dict(edges=[1], typed=[1], plain=[7])


def strip(title, sub, a, b, top, c=None, a2=None, rows=None):
    if rows is None:
        rows = [("Released", a, "pg")]
        if a2 is not None:
            rows.append(("Control today", a2, "pg"))
        rows.append(("First example", b, "nj"))
        if c is not None:
            rows.append(("Neutral ex.", c, "less"))
    x0, x1 = 100, 186
    pitch = 36
    h = 30 + pitch * len(rows)
    sx = lambda v: x0 + (x1 - x0) * v / top
    out = [f'<div class="panel"><div class="ptitle">{title}<span>{sub}</span></div>',
           f'<svg viewBox="0 0 250 {h}" role="img" aria-label="{title}: ' +
           "; ".join(f"{n} {', '.join(map(str, v))}" for n, v, _ in rows) + '">']
    for t in [0, top // 2, top]:
        out.append(f'<line class="grid" x1="{sx(t):.1f}" y1="4" x2="{sx(t):.1f}" y2="{h-20}"/>'
                   f'<text class="tick" x="{sx(t):.1f}" y="{h-5}" text-anchor="middle">{t}</text>')
    for i, (name, vals, cls) in enumerate(rows):
        y = 22 + pitch * i
        out.append(f'<text class="plabel" x="{x0-8}" y="{y+4}" text-anchor="end">{name}</text>')
        seen = {}
        for k, v in enumerate(vals):
            n = vals.count(v); j = seen.get(v, 0); seen[v] = j + 1
            cy = y + (j - (n - 1) / 2) * 9
            out.append(f'<circle class="dot {cls}" cx="{sx(v):.1f}" cy="{cy:.1f}" r="4.5">'
                       f'<title>{name}, build {k+1}: {v}</title></circle>')
        lab = ", ".join(map(str, vals))
        out.append(f'<text class="barlabel" x="{sx(max(vals)) + 9:.1f}" y="{y+4}">{lab}</text>')
    out.append('</svg></div>')
    return "".join(out)


def panels(with_c):
    ps = []
    keys = ["edges", "typed", "plain"]
    for (t, s, a, b, top), k in zip(METRICS, keys):
        if with_c:
            ps.append(strip(t, s, a, b, max(top, max(ARM_C[k]) + 1), ARM_C[k], CONTROL2[k]))
        else:
            rows = [("Before", a + CONTROL2[k], "pg"), ("After", ARM_C[k], "nj")]
            ps.append(strip(t, s, a, b, max(top, max(ARM_C[k]) + 1), rows=rows))
    return '<div class="panels">' + "".join(ps) + '</div>'


def crosscheck():
    if not ARM_C:
        return ('<div class="box pending"><h3>Running now</h3><p>Three builds with the new example, one control.</p></div>')
    return panels(False)


CSS = open(os.path.join(HERE, "style.css")).read()
BODY = open(os.path.join(HERE, "body.html")).read()
BODY = BODY.replace("{{PANELS}}", panels(False)).replace("{{FULLPANELS}}", panels(True)).replace("{{CROSSCHECK}}", crosscheck())

page = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Idiomatic Jac from neojac's skills</title>
<meta name="claude:search" content="A short report on making neojac's skills and docs lead a coding agent to write idiomatic Jac. It explains the method (build, interview the builder, score the code, change the docs, rebuild against a control), what the interviews found, the first change and its measured result on typed edges, and the limits. A read-only page of small charts, one diagram and tables.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600&family=IBM+Plex+Mono:wght@400;500&display=swap">
<style>
{CSS}
</style>
</head>
<body>
<main>
{BODY}
</main>
</body>
</html>
"""
assert "/Users/" not in page and "sk-" not in page and "—" not in page
open(os.path.join(HERE, "index.html"), "w").write(page)
print("wrote index.html", len(page), "bytes")
