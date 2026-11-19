# webapp skill versions

Words as `wc -w` of SKILL.md (frontmatter included). V1 is two skills listed together in one arm.

| Version | Words | What changed | Why (which stumbles) | Turns/run on tuning |
|---|---|---|---|---|
| v1 | 605 + 479 = 1,084 | first version: complete one-page app + server/client rules + run/browse/stop (jac-webapp); `:protect`, Login component, `pages/` routing (jac-webapp-auth-pages) | F1 to F9, plus E1114 / E1053 seen while writing references | 41.0 (4/4 pass; L1 21.0, L3 61.0; L2 not run) |
| new | 1,084 | copy of v1 (selection rule: every V1 tuning run passed) | | |
| v2 | 605 + 557 = 1,162 | `jac-webapp-auth-pages`: the route-param page example now loads its data with `can with [itemId] entry`, plus one rule on why | 2026-11-19 combined experiment: 5 of 6 runs (both arms) loaded with `can with entry`, so `/notes/a` to `/notes/b` kept the old note. Checked in the container: the example builds, moves from item to item; with `can with entry` it stays on the first | combined task only (`experiments/2026-11-19-combined`, plan v2) |
