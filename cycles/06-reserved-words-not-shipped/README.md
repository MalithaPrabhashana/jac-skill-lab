# 06. Reserved words: not shipped (2026-12-16)

**Question.** Agents name variables `entry`, `here` and `own`, which Jac reserves (E0013): 19, 11
and 5 of the 75 builds since #302. Does rule 8 of `writing-jac`, reworded to lead with those words,
stop it?

**Change tried.** Rule 8 leads with the words agents reach for, names the number types and says
`number` is not one, adds `own` and `mut`. Branch `docs/writing-jac-keywords`, not pushed.

**Builds.** Larder and Planboard, 3 builds a side, same night. A first launch was lost to an API
outage and is not counted.

| | main | with the change |
| --- | --- | --- |
| Builds that hit a reserved word | 5 of 6 | 2 of 6 |
| Builds that hit entry, here or own | 2 | 2 |

The bar, set before the results: fewer builds and entry/here/own drop. The second part failed.

**Interviews** (the two builders that still wrote `entry` with the change): both had loaded the
rule before writing any code. They named the parameter after its type (`PlanEntry` became `entry`)
and rely on `check`, which costs one quick fix. Both said a rewording would not have stopped them.

**Decision.** Not shipped. The better fix is in the compiler: E0013 could suggest a name.

**Lessons.** We skipped the interviews before editing; they would have shown the edit could not
work. Small wording edits barely move agents.
