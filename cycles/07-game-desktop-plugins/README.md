# 07. A game, a desktop app and plugins (2026-12-16 to 12-17)

**Question.** Three kinds of program no builder had tried: a raylib game (building-a-game), a
desktop app with its own menus, windows and drops (webwindow), and two plugins in one repository,
asked for as a Jaseci team member would (writing-a-plugin, shaped after Musab's plugin repos).
Where do the skills and docs lose an agent's time, and do fixes to those lines help?

**Builds.** 2 per app on the old docs (round `2026-12-16-c08a`, docs c07), every one interviewed:
six standing questions, then follow-ups from its own log. Then 2 per app on the fixed docs
(`2026-12-17-c08b`, docs c08 = c07 + the fixes as a patch), interviewed the same way. All 12
pass check, fmt and their own tests. All 12 scored blind together (`notes/blind6-key.json`).

**What changed** (local branch `docs/cycle-08`, then `docs/cycle-09`):
writing-a-plugin says where the contracts are, gives each interface version, and shows a unit
test with a test Host; apps/hosts explains own menus and windows (and that such a program keeps
no graph); `browse wait --text` matches the shown text; building-a-game reloads after a rebuild,
points to why page files are lost, and uses `entry:__main__`.

| Per build | Old docs | Fixed docs |
| --- | --- | --- |
| Plugin: tool call that first reads a contract | 33, 36 | 7, 7 |
| Plugin: calls finding contracts (builder's count) | ~14, ~11 | 3, 4 |
| Desktop: data in SQLite | 1 of 2 | 2 of 2 |
| Game: `entry:__main__` | 1 of 2 | 2 of 2 |
| Rubric: game / desktop / plugins | 100,83 / 88,88 / 81,88 | 100,67 / 94,81 / 88,88 |

The rubric is flat; the two low fixed-docs scores come from code no changed line touches.
Picture: `notes/cycle-08-before-after.svg`. PR body draft: `notes/pr-cycle-08-body.md` (not opened).

**Found in the proof round.** My own reload line was early (`starting page again` comes before
`listening on`); the game skill's test-folder rule sent both builders to the wrong folder;
building-an-app's desktop definition pointed the wrong way. Fixed on cycle-09, not re-built.

**Lessons.** Interviews with counting questions ("how many calls went to X") give a before and
after that logs alone could not. A timing line must be checked against the real log order. A
frozen docs copy for plugin work needs the abstractions and libraries beside it, as an install has.
