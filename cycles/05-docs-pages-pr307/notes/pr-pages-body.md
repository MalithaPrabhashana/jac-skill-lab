### Summary

- AI agents building Jac apps kept getting stuck on the same four docs pages.
- This PR rewrites those pages: the biggest one is split into three so an agent can read it whole, the common case comes first, there are working examples where agents went wrong, and four wrong lines are fixed.
- To test it, AI agents built the same apps 42 times on one night, half with the old pages and half with the new ones, and the code was scored without knowing which was which.
- With the new pages, one common error went from 6 of 6 builds to 0 of 4, and builders now test their AI features without calling a real model. Overall code quality stayed the same, since it was already high.

### Details

Agents read four docs pages more than any others, and those pages held them back. The page on asking a model was 48 KB, but an agent sees only about the first 30 KB of what it prints, so the last third was never read. No page showed how to keep the model in a variable, or how to test AI code without calling a real model. Four lines were wrong on 0.6.11.

![42 builds, 26 interviews, 26 docs files changed, main vs PR scored blind. E1482: 6 of 6 builds on main, 0 of 4 on this PR. Tested the AI without a model: 1 of 2 on main, 2 of 2 on this PR. The 48 KB AI page is now 3 pages under the ~30 KB an agent reads. Blind code-quality score level: 94 to 95, 95 to 94.](https://raw.githubusercontent.com/MalithaPrabhashana/neojac/screenshots/screenshots/307-results.png)

This PR:

- splits `language/by-and-sem` into three pages: `by-and-sem` (20 KB), `llm` (19 KB) and `by-answerers` (16 KB), which adds a section on testing with a stand-in for the model
- puts the common case first in `modules-layers` and `modules-wiring`, and adds the wiring rules builders missed
- moves the `@reads` rules to `decorators` with a worked mistake and fix, and updates the E1643 and E1482 rows in the `language-models-and-agents` skill
- fixes the four wrong lines, among them `[llm] model` (should be `[llm.<plugin>] model`) and `ANTHROPIC_BASE_URL` (should be `JAC_LLM_ADDRESS`)

I tested it with 42 app builds on 0.6.11, 21 on main and 21 on this branch, the same night, with 26 builder interviews and blind scoring. Every new code example was re-run on 0.6.11. Idiom scores stayed level (94 vs 95, 95 vs 94): code quality was already high after #302. The change shows in what builders did, as in the figure. Wiring errors did not drop; that part is the compiler's (below).

<details><summary>Left for the compiler, not worked around in the docs</summary>

- E2018 and E1098 don't name the missing wire, the way E2346 does.
- E2346 in a test annex suggests a plain wire, which then fails the build with E1146.
- E1643 for code in an impl annex points at the declaration, not the statement.
- `@reads`: `for (i, c) in enumerate(row)` and `zip` over a parameter are E1643, while the same loop in a comprehension passes.
- `ByError` has only a message, so a program can't tell a missing key from a timeout.
- `Part` and `PartKind` have to be imported from `llm.contract`, while `apps/stdjac` says programs don't import contracts.

</details>

<details><summary>Builds and pages, round by round</summary>

| Round | Builds | Idiom score, main | Idiom score, branch |
| --- | --- | --- | --- |
| 1, first commit | 12 | 94 | 95 |
| 3, after the interviews | 16 | 95 | 94 |
| 4, receipt reader | 4 | 82 (100, 64) | 98 (96, 100) |

On the branch, builds opened by-and-sem 13 times, llm 14, by-answerers 8, modules-layers 7, edge-references 5, modules-wiring 4. The interview transcripts and per-build numbers are kept with the runs.

</details>
