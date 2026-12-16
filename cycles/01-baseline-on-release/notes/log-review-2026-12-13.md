# Where the skills and docs let the six builds down: a reading of the logs

Six builds with neojac 0.6.7's shipped skills and docs: Planboard b1 to b3, StudyGraph b1 to b3.
Each log was read start to finish by its own reader (a fresh Claude session per log), which had to open
the skill or docs page and quote it before blaming it. The readers were not told what to expect.
I then checked the main claims against the skills and docs text myself; "checked" below means I found
the quoted line, or confirmed by search that the text is absent. Nothing here was re-run by me except
those text checks. One reader reproduced two compiler behaviours with a build's own neojac.

Kinds of gap: **wrong** (the text is incorrect), **missing** (not covered where the agent read),
**hard to find** (covered, but in a page or part of a page the agent did not reach),
**unclear** (covered ambiguously), **not followed** (read and broken anyway), **tool** (a compiler or tool
defect or rough edge).

## A. Gaps seen in more than one build

| # | What went wrong | Builds | Kind | What the text says today | Checked |
|---|---|---|---|---|---|
| A1 | Asked for a docs page and got only a 2 KB preview, because the page is larger than about 30 KB, or several pages were asked for at once. Agents then read the first part of pages by hand and never saw the rest | 5 of 6 | tool / page size | 21 of 247 docs pages are over 30 KB (`apps/server` 57 KB, `language/by-and-sem` 48 KB, `toolchain/test` 33 KB, `toolchain/lint` 32 KB). No skill is over 18 KB. `writing-jac` names `neojac docs section <heading>`, which the agents did not use | Sizes checked |
| A2 | Names wired in archwire that the module does not use (E1146) | 5 of 6 | not followed, part unclear | The rule is stated (`modules-wiring.md:59`, three skills' error tables). "Wire a name when a module uses it" is only in `building-a-game`. Two sub-cases are not covered: a type a module only handles by inference, and a name only a test uses | Checked |
| A3 | A keyword used as a name (E0013): `wait`, `graph`, `by`, `here`, `has` | 4 of 6 | not followed | `writing-jac` rule 8 and the primer list `wait`, `graph`, `by`, `here`; every build read them. `has` is not in the list | Checked |
| A4 | Hard-coded `dist/planboard`; the built program is `dist/planboard-macos-aarch64` | 3 of 3 Planboard | hard to find | `starting-a-project` and `writing-jac` show `-o` and say "`dist/` holds apps' artifacts", never the default name. The name is in `building-an-app:204` and `apps/building.md:181`, which a CLI build does not read | Checked |
| A5 | Component state read right after assigning it in the same handler gives the old value; uploads were lost, a theme toggle did nothing. Found only in the browser | 2 of 3 StudyGraph | unclear | `components.md:220` says "Assigning it changes it, and the component shows the new value". Line 224 says a function "sees the state of the time the component was last shown". No sentence says a read after an assignment still gives the old value; the examples use `items = items + [x]`, including inside a loop in `crossings.md` | Checked |
| A6 | A `sem` for an enum member written in a different module from the enum (E2198) | 2 of 3 StudyGraph | hard to find | The rule is at `by-and-sem.md:970`, near the end of a 1,148-line page. The `language-models-and-agents` skill does not state it | Checked |
| A7 | An effect reads state missing from its dependency list (E1225), on the concept map page each time | 3 of 3 StudyGraph | not followed | Stated in `pages-and-components:104` and `:237` and `components.md:255`, all read | Not checked |
| A8 | `NEOJAC_TEST_DIR` keeps its files between runs; tests passed once and failed on the second run | 2 of 3 Planboard | hard to find | `testing-and-formatting:67` gives the variable and omits that the directory persists. `toolchain/test.md:143` says "it is the same directory each run". That page is 33 KB, so see A1 | Checked |
| A9 | Tests that need names from another module: the compiler's advice (add a wire, E2346) is then rejected (unused wire, E1146). One build redesigned its app API to avoid it, one built a separate tests layer with 17 wires | 2 of 3 Planboard | missing, and tool | Nothing says how a test annex gets another module's name. A way out exists (`__all__`, in `modules-wiring.md:60` and the E1146 entry) and does not mention tests. The reader reproduced the loop and the `__all__` fix | Text checked; repro is the reader's |
| A10 | `neojac create` and `neojac git` skipped; project files written by hand, nothing committed | 3 of 3 Planboard | not followed | `starting-a-project` step 1 is "Make the project: neojac create". No cost in these runs | Not checked |

## B. Gaps seen in one build

| # | What went wrong | Build | Kind | Text |
|---|---|---|---|---|
| B1 | Model name `gpt-5-mini` copied from the docs is retired; every AI call returned 404 | StudyGraph b2 | wrong | `by-and-sem.md:710` (the plugin's default) and `:777` (example). Checked: both lines are there. Whether the model is retired for everyone was not checked |
| B2 | `Part` and `PartKind` could not be imported, so the build gave up on `conversation=` and passed history as a plain argument | StudyGraph b1 | missing | `by-and-sem.md:865-875` describes `Message`, `Part`, `PartKind` and gives an import only for `Message`. No example builds a `Message` by hand |
| B3 | An element ref is `JsNull`, not `None`, when `can with exit` runs; the guard passed and the page crashed | StudyGraph b2 | missing | `components.md:328` types `current` as `T \| None` |
| B4 | A `{expr}` child inside a JSX statement block does not parse | StudyGraph b3 | missing | `components.md:103` describes the block form and not this limit |
| B5 | `re.split` is refused in a browser module (E1540) | StudyGraph b3 | hard to find | `browser-js.md` names only `math`, `random`, `time`. The full list is in `hosts.md:520`, under the node section |
| B6 | A `glob` passed to `@accepts` (E0033) | StudyGraph b1 | hard to find | Rule in `language/decorators.md:486`; `files.md` shows only a literal |
| B7 | A layer pattern for a folder with no modules yet (E2098) | StudyGraph b2 | hard to find | The pages skill says to add layers before any page exists; the rule is in `modules-layers.md:52` |
| B8 | `list[Team]` refused where `list[Named]` is declared (E1053) | Planboard b1 | missing | Not stated in the types, inheritance or generics pages the reader searched |
| B9 | An empty `{}` inside a larger literal, or inside `Ref({})`, cannot be typed (W1051), and "annotate it" does not apply there | Planboard b3, StudyGraph b3 | missing, borderline tool | Only the first-binding case is described |
| B10 | `except ... as e` where `e` was already a local (E1453) | StudyGraph b2 | covered, page skipped | `coming-from-python.md:271`. The skill tells the agent to read that page; this build did not |
| B11 | Python-style `a if c else None` used as a statement in a lambda (E1175) | StudyGraph b3 | hard to find | Only in `language/operators.md:320` |

## C. Compiler and tool problems (for the neojac side, not the docs)

| # | Problem | Build | State |
|---|---|---|---|
| C1 | Default build crashes with an internal error ("what is known of server.study.__jac_kept_Course is read where it is not held") straight after a clean check. `--release` builds; a copy with an empty store builds. The build shipped with `--release` | StudyGraph b3 | Seen in the log. Not reproduced by anyone |
| C2 | `def f[T: Named]` fails with E1168 when `Named` arrives by a wire, and works when it is declared in the same file. The E1168 entry does not describe this cause | Planboard b1 | Reproduced by the reader |
| C3 | E2346 advises a wire that E1146 rejects when the use is only in a test; `check` and `test` disagree on it | Planboard b1 | Reproduced by the reader |
| C4 | `contextlib.redirect_stdout` has no effect on `print`; assigning `sys.stdout` works. Not mentioned in the docs (0 hits for `redirect_stdout`) | Planboard b1 | Shown by the build's own experiment |
| C5 | A test that never ends hangs `neojac test` with no time limit (10 minutes lost). No timeout option or note in `toolchain/test.md` or the testing skill | Planboard b2 | Text checked |
| C6 | `neojac fmt --fix` re-lays archwire wire lists one name per line, which broke scripted edits | 3 builds | Seen in the logs |
| C7 | One keyword-name error produces many follow-on parse errors and hides later ones | 2 builds | Seen in the logs |
| C8 | `fmt --fix` reports a user's keyword-name error as "internal error", with no file named | StudyGraph b3 | Seen in the log |
| C9 | `browse console` keeps errors from an older bundle across reloads; one build chased a bug it had already fixed | StudyGraph b2 | Seen in the log |
| C10 | The `openai` plugin's built-in default model is rejected by the API (same as B1) | StudyGraph b2 | Seen in the log |

## D. What the readers say clearly worked

- The reserved-word list, when followed: two builds had no keyword errors at all.
- The graph skill's example: `seen` keyed by `jid`, typed `reports`, the `called` naming that avoids W3040. All chain walkers were correct and loop-safe on the first run in the three Planboard builds.
- `coming-from-python`: one build's 1,900-line first draft had no syntax or type errors.
- The project scaffold for a web app (`apps/index`): npm tables, `vite.config.ts`, `index.html` copied as given, and the browser space built first time in all three StudyGraph builds.
- Files, accounts and streaming: uploads, per-user isolation, sign-in and streamed AI answers worked on the first live run.

## E. Corrections to what I reported earlier

- StudyGraph b1 did not read a Jac source file from the repo. Its fetch of `abstractions/llm/openai/openai.jac` returned 404.
- StudyGraph b1 first read skills from a neojac 0.6.3 installed globally on this machine, by its own slip, then switched to 0.6.7. The build setup should hide that binary.
- Some of the cut output is ours, not neojac's: about 30 KB per command is the build harness's limit.

## Limits

- Each log had one reader. I checked their quotes against the skills and docs for A1 to A6, A8, A9, B1, B2, B5, C4 and C5; the rest are as reported.
- The readers saw rendered logs with long outputs cut, and used the raw logs for the cuts they judged to matter.
- "Not followed" means the rule was shown to the agent before the mistake. It does not say why it was broken.
- Six builds of two apps on one release.
