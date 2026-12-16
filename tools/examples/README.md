Run every ```jac block of a docs/ tree against the installed neojac.

1. run.py <docs> <out>: each block alone as main.jac; compares `# expect:` codes. Writes out/results.json.
2. Then mark blocks under `<!-- example: not checked: ... -->` (results2.json step, see session notes 2026-12-16).
3. browser.py / cpy.py: marked browser-space and cpython-space blocks inside a real project.
   The template project must have no dist/ (a stale dist breaks the link). Run `neojac run` from the shell:
   from the Python harness it failed to link every time, by hand it passed (cause unknown).
Paths inside the scripts point at the 2026-12-16 scratchpad; change E= before reuse.
