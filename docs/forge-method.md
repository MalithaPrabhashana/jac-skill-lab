# The Skill Forge method

A method for keeping Jac's skill package proven good, rerun every time skills are improved or Jac
releases. It finds where agents fail, writes tests only a real feature can pass, writes or improves
a skill, proves it inside the whole package with a fixed statistical rule, and hands a person a
short decision.

This is a living document. It started on 2026-12-04, when the lab ran alone for a day to make the
method itself reliable. The step-by-step reasoning, with every question asked before money was
spent, is in [experiments/2026-12-04-method-day/DECISIONS.md](../experiments/2026-12-04-method-day/DECISIONS.md).
The older contract-test method is in [method.md](method.md).

## The loop

```mermaid
flowchart TD
    R[Jac release or skill change] --> D[Discover: list areas, probe each with today's package]
    D --> T[Write a practice test per area]
    T --> G{Test gate}
    G -- rejected twice --> S[Area skipped, logged as untestable]
    G -- accepted --> P[Probe: students build the practice app with today's package]
    P --> K[Pick the biggest gap]
    K --> E[Write the hidden final exam, sealed away from the tuner]
    E --> G2{Test gate}
    G2 -- accepted --> U[Tune: write or revise one skill from the failed runs]
    U --> V[Practice batch with the package plus the new skill]
    V -- not fully working, rounds left --> U
    V --> F[Final exam: package vs package plus skill]
    F --> DR{Decision rule}
    DR -- inconclusive --> F
    DR -- accept or reject --> H[Person approves or rejects on the dashboard]
```

Every student run happens in a no-network container. A judge agent uses each built app in a
browser against the test's checklist and never sees the code.

## The test gate

A test is trusted only if the judge can tell a working app from a broken one. Until 2026-12-04 the
test writer also chose the broken apps, and it chose generic defects (a list in the wrong order,
nothing saved). So nothing checked that an app *without the feature* fails, and on 2026-11-25 eight
apps that did not stream passed a streaming exam.

Now a separate adversary agent, which never sees the checklist (the forge moves it out of the folder
while the adversary works), builds the cheapest believable fake of the feature. The test must catch
it.

```mermaid
flowchart LR
    W[Test writer] --> REF[Reference app]
    W --> CL[Checklist]
    W --> KB[Two known-bad apps, one defect each]
    W --> AIt[Area items: which checks need the feature]
    REF --> ADV[Adversary: fake the feature, checklist hidden]
    ADV --> FK[fake-feature app]
    REF --> J[Judge in a browser]
    KB --> J
    FK --> J
    CL --> J
    J --> OK{Reference passes all, each known-bad fails its item, every fake fails at least one area item?}
    OK -- yes --> RV[Fresh reviewer: is the reference real, can a correct app fail unfairly?]
    RV -- usable --> A[Test accepted]
    RV -- changes or not usable --> RW
    OK -- no --> RW[Writer gets the results and the fake's notes, one retry]
```

The test writer also lists which checklist items need the area's feature (`judge/area_items`, three
or more). Every fake must fail at least one of them (at first "more than half"; D8 relaxed it). This came from the first audit (E1): the old
streaming exam did catch the fake, but on one item out of nine, so a non-streaming app still scored
89%. Re-reading the 11-25 runs showed the streaming item failed in 7 of 8 apps in every setup: the
differences between setups came from login, saving and lists, not streaming.

The mechanical gate checks the checklist against apps; it cannot tell whether the reference itself
is honest. In E2 the writer's "working" streaming app waited for the whole answer and then revealed
it one word every 0.3 s, so a typewriter passed and a real fast stream would have failed. A fresh
reviewer agent with a fixed brief (`playbook/forge/REVIEWER.md`) caught it, so the review is now
part of every gate. Features that show only as timing are marked `needs_env` at discover time: they
need the lab to slow the model down during judging before they can be tested in a browser.

Any existing test can be audited with `lab/check_test.py`, and one test can be written through the
whole gate with `lab/check_test.py --write exam|practice`.

## What a skill is scored on

```mermaid
flowchart LR
    C[Checklist items] --> AI[Area items: need the feature]
    C --> OI[Other items: login, saving, lists]
    AI --> SC[Skill score: decides accept or reject]
    OI --> GU[Guard: may not fall more than 10 points]
    GU --> SC
```

A package question (how to load skills, which skills to ship together) uses the whole checklist.

Some items only mean something after an earlier one worked. "After Alice removes the share, Bob no
longer sees it" passes for free when Bob never saw it. A test lists those in `judge/depends`
(`8: 6`), and scoring fails item 8 whenever item 6 failed. E5 needed this: sharing worked in none of
16 apps, yet the tuned skill scored +17 points on area items (p = 0.041, which the rule called an
accept), all from item 8 passing in apps where nothing had been shared. With the dependency the
gain is zero.

```mermaid
flowchart LR
    I6[Item 6: Bob sees the shared recipe] -->|failed| X[Item 8 counts as failed]
    I6 -->|passed| I8{Item 8: after un-share Bob no longer sees it}
    I8 -->|pass| P[counts]
    I8 -->|fail| F[fails]
```

## The decision rule

One rule for every "is B better than A" in the lab, fixed before any data: [lab/decide.py](../lab/decide.py).
The score of a run is the fraction of checklist items its app passed.

```mermaid
flowchart TD
    S[Runs of A and B] --> N{At least 8 each?}
    N -- no --> M[Inconclusive: run more]
    N -- yes --> G{B better at all?}
    G -- no --> RJ[Reject]
    G -- yes --> Q{At least +10 points, one-sided p below 0.05, no fewer fully working apps?}
    Q -- yes --> AC[Accept]
    Q -- no --> C{24 runs each already?}
    C -- yes --> RJ
    C -- no --> M2[Inconclusive: run as many more as a power estimate asks]
    M --> S
    M2 --> S
```

Why: single apps on the same setup range from 0 to 100% of checks, so three runs each decide
nothing. The forge's final stage loops on this rule until it can call it.

## Keeping the forge's own agents honest

E4 (the first whole run of this version) found three ways the forge's agents or rules went wrong,
each now handled in code and covered by `lab/test_forge.py`:

| What went wrong | Fix |
|---|---|
| A test writer started the judge in the background, replied "I'll report back", and its one-shot run ended with no broken apps written | Every forge agent is told it is one-shot (no background work); a free completeness check sends an unfinished writer back once before any judging |
| On a retry, a new adversary built a new fake the writer had never seen, so the retry could never converge | Fakes accumulate; a retry is judged on all of them. A fake no user could notice through links and buttons is recorded in `judge/BLIND_SPOTS.md` |
| "A fake must fail most area items" rejected a good exam: a clever fake (a copy shared instead of a live link) honestly failed only the one item about liveness | A fake is caught when it fails at least one area item; the area score keeps the gap visible |
| No student ever opened the tuned skill (0 of 3, twice), so its practice "jump" was noise | A version opened in under half its runs is reported "not opened", never better or worse |
| E7: a good test was thrown away because the reviewer wanted two `judge/depends` lines the writer left out (D11) | The reviewer gives the missing lines itself; they can only make passing harder |
| E7: the reviewer thought caught fakes were uncaught, because fakes have no EXPECT file (D12) | The reviewer gets the gate's result lines and is told fakes have no EXPECT by design |
| E7: a fake that only loses data if you close the page within 1.5 s was called "visible" (D13) | "Visible" means visible to the judge at 1 to 3 s a step; anything faster is a recorded blind spot |
| E7: the adversary wrote the exam's fake to the lab root, because its path was relative and the exam is sealed outside the lab (D14) | The adversary gets an absolute path inside the test folder |
| E8 (found in code before it bit): an inconclusive final with little budget left would stop with no verdict or report (D16) | Extensions are sized to the budget left; if it cannot pay for two more runs a side the run ends inconclusive, names the budget, and writes the report |
| E8: a test writer gated its own test with `lab/check_test.py`, spending outside the run's budget | Writers do not run the judge; the forge's gate follows at once |

```mermaid
flowchart TD
    V[Tuned skill version] --> O{Opened in at least half its runs, or package preloaded?}
    O -- no --> NO[Not opened: fix the description or preload; no verdict]
    O -- yes --> F[Final exam on area items, guard on the rest]
    F --> R[accept / reject / inconclusive]
```

## The tuner proves causes, it does not restate the reference

In E4 two skill versions described the reference's sharing code correctly and sharing still failed
in every student app. Describing the right code is not enough: the tuner has to find what students
actually write instead and show that this is what breaks. `playbook/forge/TUNER.md` now makes it
diff failing apps against the reference and prove each cause by breaking and fixing a copy of the
reference in the sandbox before it writes a rule.

```mermaid
flowchart TD
    F[Area item fails in most runs] --> D[Diff two failing student apps against the reference]
    D --> C[One sentence: students do X, the reference does Y]
    C --> B[Copy reference, change Y to X, run it]
    B -- feature breaks --> R[Rule: write Y, not X]
    B -- still works --> D
    R --> N[Next round reads the new failures]
```

In E6 this found one cause per round, each proven, and each one I had not fed it:

| Round | Cause found | Practice apps where sharing worked |
|---|---|---|
| v1 | sharing stored as a username list on the node; the other user's root never reaches it | 0 of 3 |
| v2 | students `allow_root` their own Profile to themselves (does nothing); the reference uses `grant` | 1 of 3 |
| (exam) | shared recipe is listed but opening it says "Recipe not found" (my guess: the detail page reads only the viewer's own root; not checked) | not yet tuned |

The exam then showed what looks like a third cause the practice app never hit. Two rounds were not enough for an
area with three separate traps, which is a reason to let the tuner keep going while each round
proves a new cause.

## Practice tests

The tuner gets two or more practice apps for the picked area (`--practice-tests`, default 2), each
with its own checklist, and sees the failures on all of them. The final exam is yet another app.
On 2026-11-23 a skill tuned on one practice app went from 3% to 81% there and did nothing on the
exam.

## Every test of an area checks the same capabilities

A different app is not enough; the tests must check the same thing. In E7 the area was "JavaScript
in the page". The practice test checked live countdown timers, the exam checked a draft kept in the
browser across reloads. The skill learned timers (3 of 3 practice apps fully working) and the exam
could not see it: both arms failed the same two items in every run.

So the first practice test defines the area's capabilities: its area items. The exam writer and any
extra practice writers get those items and must test the same capabilities in their own app, and the
reviewer checks each area item against them (D15). The exam stays hidden from the tuner. Discover
also keeps areas narrow: one capability a user notices, not a family of unrelated features.

```mermaid
flowchart TD
    P1[First practice test] --> CAP[Its area items = the capabilities]
    CAP --> P2[Extra practice tests: same capabilities, other apps]
    CAP --> EX[Final exam: same capabilities, another app, sealed]
    CAP --> RV[Reviewer: every area item maps to a capability]
    P1 --> T[Tuner sees practice failures only]
    P2 --> T
    T --> SK[Skill]
    SK --> EX
```

## Testing the forge itself

`python3 lab/test_forge.py` runs every stage offline with stand-ins for the paid parts: a good skill
is accepted, a skill that breaks other items is rejected, and a test whose fake passes is rejected
twice. A deliberately broken area-item lookup makes it fail, so it is not a green gate that checks
nothing.

## The package

Skills are always judged inside the whole package, never alone: on 2026-11-25 the same streaming
skill scored 35% when the agent had to open it and 75% when every skill was preloaded. The forge's
`--base-arm` sets the package, and an arm with `@preload` puts every skill's text in the agent's
context from the start.

## Improving a skill that already exists (D17)

The forge's output is a change to a skill, never a second copy of it. Two ways in:

- `--improve <skill folder>`: improve that skill, for example one from the jaseci repo copied into
  the lab. Discover probes only the areas the skill is meant to cover. If the package does not hold
  the skill, every setup (probe, tuning, final) starts from the package plus it, so the run measures
  the change and nothing else.
- Without it the forge writes `jac-<area>`. If the package already has a skill of that name (E8's
  `jac-byllm` and the package's v5 had the same name and were both preloaded), the new version
  replaces it.

In both cases v1 starts as a copy of the old skill and the tuner edits it. Each tuned arm swaps the
old folder for the new one, the final compares old against new, and the report writes
`experiments/<experiment>/forge/skill.diff`, a patch against the old skill ready for a PR in the
skill's own repo. Offline scenarios 12 and 13 check this; with the old "add beside it" code the
test fails.

## A test can require the area's Jac feature (D19)

Tests check what a user sees, so an app that skips the Jac feature can pass. H2a found it: without
`jac-byllm`, the apps that worked called the OpenAI SDK from Python or sent hand-written HTTP
requests. `judge/requires` names the feature as `jac_use` keys from `lab/jac_static.sh` (`by_llm`,
`walkers`, ...); an app without it scores 0 on the area items. Offline scenario 15 checks it.

## Trust checks and what each skill adds (night of 2026-12-06)

Three experiments asked whether the engine can be trusted before it is used more widely
(DECISIONS.md, H1 to H3):

| Check | Result |
|---|---|
| Does an accept replicate on fresh runs? | Yes: E8's skill +75 again |
| Does a same-name placebo skill pass? | No |
| Does a skill teaching a planted mistake lose to the right one? | Yes, by +66 |
| Does each package skill help on its own area? | auth pages +45; byllm v5 hurts; graph unclear |
| Does a small-test gain carry to a 400-line mixed app? | Yes, +55; sharing breaks every app |

Two lessons went into the method: area items count only in apps that use the area's Jac feature
(D19), and a bigger mixed test is a cheap way to find the area that breaks whole apps.

## How long a run takes, and reusing tests (D18)

`python3 lab/time_report.py <experiment>` splits a run's time by stage. E7 took 11h 20m and E8
9h 01m; writing tests was 57% and 47% of that, the final 35% and 15%. `--reuse-tests` reuses
practice tests earlier runs got through the gate (about 3 to 4.5 hours saved on those two runs) and
always writes a new hidden exam, since old exams sit in the lab tree where a tuner could read them.
Student runs (probe, tuning, final) go 2 at a time on this laptop; a machine with room for 4 roughly
halves those stages. Offline scenario 14 checks reuse.

## After a Jac release: the sweep

The forge fixes one gap at a time. After a release we also want to know, quickly, whether anything
that used to work broke. `lab/sweep.py` builds every listed test a few times with today's package,
scores each like the forge (area items after depends), and flags a fall of 20 points or more against
the previous sweep. Three runs prove nothing, so a flagged area then gets an 8-a-side package test
judged by the decision rule.

```mermaid
flowchart LR
    R[Jac release] --> SW[Sweep: every test, 3 runs]
    SW --> C{Fell 20 points or more vs last sweep?}
    C -- no --> OK[Nothing to do]
    C -- yes --> PT[Package test, 8 a side, decision rule]
    PT --> F[Forge the area if the rule confirms the drop]
```

The first baseline is `experiments/2026-12-06-sweep-0392` (jac 0.39.2, today's package, 7 accepted practice tests). Pass it as `--baseline` at the next release.

## Reading a run

The dashboard (`lab/dashboard.sh`, http://localhost:8800) shows each run step by step. The final
exam step shows both setups' scores on the area checks and the decision rule's verdict and reason,
for example "Inconclusive: +6 points with p = 0.243 on 16 runs each". Colours follow the verdict, so
a gain the rule does not accept is not shown as a win.

## Rerunning it

```
python3 lab/forge.py <experiment> --budget 150 --practice-tests 2 --rounds 3 --base-arm new-all-v3-preload
python3 lab/forge.py <experiment> ... --improve areas/byllm/skills/v5/jac-byllm   # improve an existing skill
python3 lab/forge.py <experiment> ... --reuse-tests   # reuse gated practice tests, new exam
python3 lab/time_report.py <experiment>   # where the run's time went
python3 lab/test_forge.py      # after any change to lab/forge.py or lab/decide.py
python3 lab/test_sweep.py      # after any change to lab/sweep.py
python3 lab/sweep.py <experiment> --arm new-all-v3-preload --baseline <last sweep>
python3 lab/check_test.py ...  # audit one test through the gate
```

A stopped forge resumes from `experiments/<experiment>/forge/state.json` with the same command and
never re-runs a finished student run. Day one (2026-12-04 to 05) spent about $185.

## Journey so far

| Step | What changed in the method | Evidence | Status |
|---|---|---|---|
| 1 | Adversary fake in the test gate | E1: it caught the fake on only 1 of 9 items | done, led to step 1b |
| 1b | Score the area items, guard the rest | E2: the writer's own reference faked streaming | done, led to 1c |
| 1c | Reviewer agent in the gate; timing-only areas need an environment change | E4: both practice tests (persistence, sharing) passed gate and review; fakes failed 5 of 5 and 2 of 3 area items | done |
| 2 | One decision rule, adaptive final exam | on 11-25 data: B reject, C vs A inconclusive (needs ~22 runs each) | done |
| 3 | Health check before every batch | | done |
| 4 | Package loading as a measured choice | E3: new-all-v3 with and without preload | waiting on a strict exam |
| 5 | Several practice tests per area, to stop overfitting | offline test | built, not yet used on a run |
| 6 | Forge runs end to end on a fresh area with no help | E4: reached tuning after 3 method fixes; both skill versions never opened, stopped before the final ($73) | partly |
| 6b | Preloaded final for the tuned skill | E5: sharing worked in 0 of 16 apps; rule first said accept (+17, p = 0.041) | reject, after step 7 |
| 7 | Item dependencies (`judge/depends`), area and depends marked in the report | E5's accept came from a vacuous item; offline scenario 9 | done |
| 8 | Tuner must explain failures against the working reference and verify by running both | E6: two proven causes in two rounds, first working sharing app in 28 | done |
| 9 | E6 final: package vs package + v2 on the hidden exam | 16 runs each: +6 points on area items, p = 0.24; other items 76% to 94% | inconclusive, stopped at cap |
| 10 | E7: fresh area (js-interop) end to end, no manual step | ran discover to final alone; 4 method bugs fixed on the way (D11 to D14); skill perfect on practice; on the exam an accept (+24 points, 24 runs each, p = 0.000), from one general line (localStorage, no import: 24 of 24 apps used it vs 9 of 24), not the timer material it was tuned on | accept, led to step 11 |
| 11 | Same capabilities in every test of an area; narrow areas (D15) | offline test with a negative control; helper checked on E7's real test; E8's second practice test matched the first's four abilities | done |
| 12 | The final ends with its verdict when the budget runs out (D16) | offline scenario 11; old code stopped with no verdict | done |
| 13 | E8: fresh area (byllm) end to end, two practice tests, no step by hand | 3 of 3 tests through the gate; tuner proved a cause each round (50%, 67%, 79% on practice); hidden exam 6% to 88% of area items, 7 of 8 apps fully working vs 0 of 8, p = 0.001; read run by run | accept; goal criteria 1 to 5 met |
| 14 | Output is a change to an existing skill, never a duplicate name (D17) | offline scenarios 12 and 13, with a negative control | built, not yet used on a run |
| 15 | Time per stage; reuse gated practice tests (D18) | E7 57% and E8 47% of time writing tests; offline scenario 14 with a negative control | built, not yet used on a run |
| 16 | A test can require the area's Jac feature (D19) | H2a: working apps without jac-byllm skipped `by llm`; offline scenario 15 with a negative control | built; first use pre-registered for the next run |
| 17 | H1 trust checks on E8's exam | replication +75; placebo not accepted; planted mistake caught +66 (8 runs each, 4 setups interleaved) | done: the measuring is trustworthy |
| 18 | H2 each skill's own value (package minus one skill) | auth pages +45 accept; byllm v5 worse than no skill (its apps crash, the others skip `by llm`); graph inconclusive at cap | done: the package is uneven; led to D19 |
| 19 | H3 bigger mixed app (400 lines, login + AI + saving + sharing) | E8 v3 +55 on the AI checks, p = 0.001, 15 runs each; sharing failed in all 30 apps | done: gains carry over; sharing caps whole apps |
| later | Dashboard: new stage (more practice), review events, decision verdicts | | after E4 |
