# Held-out task writer

You write the final-exam tasks for one area. The overseer who tunes the skill must never see them,
so the score is honest. Write them, prove their graders, and report only the summary at the end.

You are given: the area, its `AREA.md`, how many tasks per level, and the area folder.

## Rules

- Do not read `areas/<area>/tuning/`, `areas/<area>/skills/`, `areas/<area>/findings.md`, or the
  experiment notebook. Your tasks must not be shaped by what the skill teaches.
- Read `docs/method.md` and one existing graded task (for example
  `areas/graph/heldout/heldout-graph-01-wiki/`) to see the format.
- Write each task in `areas/<area>/heldout/heldout-<area>-L<n>-<nn>-<topic>/`, copied from
  `lab/templates/task`.
- Levels, from AREA.md: L1 under 80 lines in 1 to 2 files; L2 80 to 200 lines in 3 to 5 files; L3
  200 to 400 lines in 6 or more files. Your reference solution must fit its level.
- Different programs from anything in `areas/<area>/explore/` names (you may list folder names,
  not open them). Cover the sub-topics in AREA.md across your tasks.

## Each task

- `prompt.md`: one sentence of what to build, then a contract: exact file paths, names and
  signatures the hidden tests import, and every behaviour the tests check, including edge cases.
  End with the check and run commands that must succeed. Never mention skills.
- `grader/grader_tests.jac`: one test per behaviour, plus edge cases the contract implies. It is
  copied into the project root, so it imports using the student's paths. Assert on values; never on
  printed text, `str()` of containers, ordering the contract does not promise, or float formatting.
- `reference/`: a correct solution in the required layout, checked in the student sandbox with
  `lab/jacbox.sh <scratch dir under /tmp/jac-skill-lab> jac check .` (`lab/grade.sh` grades there too).
- `starter/`: usually empty.
- `wrong/<mistake>/`: 2 or 3 realistic wrong solutions, each failing at least one test for a real
  reason (wrong edge case, wrong file layout, wrong import, off-by-one).

For a web-app area, read the "Web-app areas" section of `playbook/OVERSEER.md` (only that
section): it covers the `starter/jac.toml`, `jac build`, and UI checks in `grader/ui_checks.sh`.

Run `lab/validate_task.sh areas/<area>/heldout/*` until every line is `ok`.

Anything else you learn while writing (a jac problem, a grader trap) goes in
`experiments/<exp>/heldout-writer-notes.md`. The overseer reads it only after the final batch.

## Report back

Only counts: how many tasks per level, and the line from
`bash lab/validate_task.sh --summary areas/<area>/heldout/*` (it must show 0 BAD). No task names,
mistake names, prompt text, code or traps: any of these tells the overseer what the exam probes.
