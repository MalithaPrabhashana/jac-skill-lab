# Judging Jac that is not a web app (design, not built)

Every forge test today is a web app: `lab/judge.sh` serves it with `jac run main.jac` and a judge
agent uses it in a browser. Much of Jac is not a web app: command-line programs, walkers over a
graph run from `with entry`, byLLM scripts, libraries other Jac code imports. To call the method
general, the forge has to test those too. Nothing below is built yet.

## What stays the same

The judge is the only part that knows about the browser. Everything after it reads one JSON line,
`{served, passed, total, items:[{id, verdict, evidence}]}`: the gate (fakes must fail an area item,
known-bad apps must fail their item), the reviewer, area items, `judge/depends`, `lab/decide.py`,
the sweep and the dashboard. A new kind of judge only has to print the same line.

## Three judge modes

A test folder says which judge it needs in `judge/mode`; no file means `web`, so every test on disk
keeps working.

| Mode | Judge | For |
|---|---|---|
| `web` | today's agent with `jac browse` | apps a user clicks through |
| `cli` | an agent whose only tool runs the program | programs a user runs in a terminal |
| `script` | a fixed check program, no agent | libraries and walkers whose result can be checked exactly |

### `cli`

The test adds `judge/run.md`, written for a user: how to start the program, what to type, which
files it reads and writes. The judge gets a copy of the app (code mounted outside its folder, as for
`web`), a scratch folder with the input files, and one tool, a wrapper that allows only the commands
`judge/run.md` names: `jac run main.jac ...`, and `cat`/`ls` inside the scratch folder for files the
program wrote. It never sees `main.jac`. Checklist items stay in user terms ("running `add milk`
twice lists milk once").

### `script`

The test adds `judge/check.jac`, run in the student sandbox against the student's code; it prints
the JSON line itself, one item per checklist line. It is cheap (no judge agent: the judge was $0.73 of each E8 final
run, about half its cost), fast and has no judge noise. The risk is the one hidden tests always had: a student can pass by
hard-coding what the checks look for. The gate already guards against that: the adversary builds a
fake from the prompt alone, and a fake that passes the area items rejects the test. The reviewer
also checks that no item can be passed by a constant.

## What changes

1. `lab/judge.sh` reads `judge/mode` and dispatches; the `web` path is unchanged.
2. `playbook/forge/DISCOVER.md` asks for a mode per area; `TEST-WRITER.md` gets a section per mode
   (what to put in `run.md` or `check.jac`, known-bad programs instead of apps).
3. The student prompt drops "it must serve on port 8000" for non-web tests.
4. `lab/test_forge.py`: a scenario per mode with stand-in judges, and a gate scenario where a
   `script` test's fake passes by hard-coding (it must be rejected).

## How we would know it works

One forge run on a non-web area, end to end like E7 and E8: tests through the gate, a tuned skill,
a hidden-exam verdict. Candidate areas from the jac docs that the package covers poorly today:
walker traversal results printed from `with entry` (`cli`), and a `def` over a graph checked
exactly (`script`). Cost should be below a web run, since `script` has no judge agent and `cli`
needs no browser.
