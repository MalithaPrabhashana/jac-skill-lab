### Problem

The skills an agent reads before building an app repeat themselves, and still leave out what agents most need. The same rules (`human_mode`, the clean lint rules, the notes annex, layer sizes) are written out in up to ten skills, so an agent reads them five or six times in one build. Meanwhile 16 of 23 agent builds left the skills to read the wiring docs, and wiring was where builds lost the most attempts.

This PR gives each rule one owner, adds a section on wiring modules, fixes lines that are false on 0.6.11, and moves tool detail back to the docs pages that already hold it.

It builds on #281 and includes #291's commit (three files), so it can replace #291. The changes of its own are the last two commits.

### How I found it

I used agent builds of three apps on 0.6.11: a recipe web app with AI, a command-line project planner, and a command-line AI gardening assistant. Each was built by a fresh Claude Code session (Opus 5.5) given only the request text.

- I counted what each of 23 earlier builds read. `starting-a-project` was read in 18, `writing-jac` in 16, and `building-an-app`, `language-models-and-agents` and `modelling-with-graphs` in 13 each. `language/modules-layers` was read in 16, `reference/jac-toml` in 13 and `language/modules-wiring` in 12.
- I asked nine builders, after their builds, which lines they read twice, found wrong, could not find in a skill, or did not need.
- Three passes over the skills checked every claim by compiling and running it on 0.6.11.
- After the first test round I asked the six builders who used the edited skills the same questions. Their answers led to the second commit.

### What changed

15 skills and the primer, +204 -394 lines including #291's three files. The seven most-read skills are 11% shorter (90 KB to 80 KB).

One owner per rule:
- `writing-jac` step 1 owns `human_mode` (one sentence, pointing to `neojac docs human_mode`), and step 2 owns the clean rules and the notes annex. The other skills now point to them.
- `starting-a-project` step 4, "Wire the modules", owns wiring. It says what a wire lists (every name the consumer spells, including an edge type used only in `+>:E:+>` or `[->:E:->]` and a type used only in an annotation), one wire per pair, the `include` wire for names only tests use, the E1144 way to get an exact wire, layer sizes, and a table of the wiring errors whose message names the cause. The layer-size rules and archwire error rows are gone from `building-an-app`, `pages-and-components`, `building-a-game`, `writing-a-plugin` and `porting-from-the-reference-design`.

Added, because builders went to the docs for it:
- `modelling-with-graphs`: deleting a node or an edge (`a del ->:E:-> b`), an edge's two ends (`[e <--][0]`, `[e -->][0]`), `[edge a ->:E:-> b]`, a walker ability's impl (`impl W.ab with T entry`), and E1136 and E0026 rows.
- `building-an-app`: the endpoint path (`<dotted module>/<name>`, `{"args": ...}`, `calls.json`, the token from register and login).
- `pages-and-components`: `neojac browse` refs (`@e3` from `snapshot -i`, a new snapshot after a reload, `wait --text`, `set viewport`).
- `language-models-and-agents`: the `openai` plugin setup, and where a `sem` goes (E2198).

Fixed, each checked on 0.6.11:
- `writing-jac`: `class` does build. E5090 is only a `class` deriving from an `obj`. A project module is wired, never imported.
- `language-models-and-agents`: `Piece` is wired into each module that spells it, not "both sides" (E1146).
- `pages-and-components`: the "known defect" about adding a page does not reproduce, and `dist/web-<platform>` is one program.
- `building-an-app`: the spawn reply includes `"tag"`.
- `testing-and-formatting`: `NEOJAC_TEST_DIR` is kept between runs.

Moved to the docs pages that already cover them: create's sample output, `.jac/` contents, rare `jac.toml` keys, the desktop installer details, the background-run recipe, the dom plugin details, and most of `using-npm-packages` step 3.

### Results

Nine builds on the docs this PR starts from (main with #281 and #291) and nine on this PR, three per app, the same day. Each build got its docs through `NEOJAC_CARRIED`, so only the text differs. All 18 pass `neojac check`.

Each build was scored against a list of 17 graph and project idioms by one scorer per app, which did not know which docs a build had. The scores are the share of points, higher is better:

| | Before | This PR |
| --- | --- | --- |
| Recipe web app | 90, 89, 90 | 93, 97, 93 |
| Command-line planner | 80, 87, 93 | 93, 87, 97 |
| Gardening assistant | 90, 100, 93 | 93, 93, 97 |

What the agents did during the build, average per build:

| | Before | This PR |
| --- | --- | --- |
| Errors from `check`, `run` and `test` (web app) | 37 | 14 |
| Errors (planner) | 63 | 43 |
| Errors (assistant) | 44 | 35 |
| W3055, a body written inline (all three apps) | 19 | 2 |
| Docs pages read, KB (web app) | 114 | 22 |
| Docs pages read, KB (assistant) | 63 | 38 |

In the planner, no build with this PR searched for loops by hand (all three before did). None kept its nodes outside `root` (two of three before did). The assistant scored the same before and after. Cost per build stayed about the same ($4.30 to $7.90 depending on the app).

<details><summary>What I did not put in, because it belongs to the compiler or the tools</summary>

These came up in the builds and the audits. I left them out of the docs on purpose, since a page that works around them goes wrong once they are fixed:

- A missing wire shows as W2001, E2018 or E1098 depending on what is missing, and only E2346 names the wire to add.
- E2346 suggests a second wire for a pair that already has one.
- An edge type that is not wired, used only in an impl annex, passes `neojac check` and fails `neojac build`.
- `snapshot` prints `ref=e3`, but commands take `@e3`.
- `neojac test` on a module with no tests exits 0 with `0 passed; 1 of 1 module passed`, where the table says "no tests found" is status 5.
- A docstring inside a function body gives E0002 "missing ';'".
- The `openai` plugin's default model, `gpt-5-mini`, is answered 404 by OpenAI for the keys these builds used.

I can open issues for these separately.

</details>

### Limits

- Three builds a side for each of three apps. The score differences are small (a few points), but they never go the wrong way on average. The error and W3055 counts move more.
- Three builds were cut by a usage limit and resumed in their own sessions. A resumed build costs more, because the whole session is reloaded.
- "Docs read" counts only pages printed by `neojac docs`, not pages the agent saved to a file and read later.
- The planner had more wiring errors with this PR in one build (28). Most were E2018 "unknown type" for a batch of unwired types, one of the compiler messages above.
- The builds ran before #298 added `designing-interfaces`; this PR does not touch that skill.
- The npm details in `using-npm-packages` step 3 and the desktop installer details in `building-an-app` now live only in `neojac docs npm` and `neojac docs installing`. I tested that cut with two apps that need it, one build a side; the results are in a comment below.
- The `porting-from-*`, `adopting-a-repository`, `writing-a-plugin` and `building-a-game` edits only remove repeated text; no build here exercises those skills.

`neojac python -I scripts/check.py` with 0.6.11 gives 79 checks, 0 failed, 9 left out.



