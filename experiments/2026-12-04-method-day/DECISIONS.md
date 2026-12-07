# Method day, 2026-12-04: decision log

Malitha left the lab to me for about a day, with no check-ins. His goal is a reusable, systematic
method for finding skill areas, writing tests, writing and improving skills, and judging them as a
package, which can be rerun every time skills change. Skill files are not the deliverable. Every
experiment today exists to prove or disprove a change to the method, and every change lands in the
platform (lab/forge.py, playbook/forge/, lab/*), not only in this folder.

Rules: $200 cap for the day, judges included. Local branch `method-day` only, no push. Before each
spend I write the question, what result means yes or no, and what I do in each case. A fresh agent
reviews new tests and big decisions. I stop on the cap, on two infrastructure failures in a row, or
on a decision that is really his.

The plan below is a starting point from what we knew on 12-04. Malitha asked me to change it when
results point elsewhere, including areas we have not thought about. Each change of direction gets
an entry: what I saw, why it changes the plan, what I drop or add. The goal (a reusable method)
does not move. Budget: start at $200, may go past it to finish a run that is proving something;
$400 hard ceiling. Every extra dollar is logged with its reason.

## Where the method stood this morning

What the last runs showed is wrong with the method (not with the skills):

1. Tests can be passed by a fake. The streaming exam's two broken apps were chosen by the test
   writer and broke generic things (a list, saving). Nothing checked that an app *without the
   feature* fails, and 0 of 8 non-streaming apps were caught (2026-11-25).
2. The tuner tuned on one practice task and overfit it (practice 3% -> 81%, exam 41% vs 41%).
3. The final decision is "mean better than mean" on 3 runs each; single apps range 0..9 of 9, so
   that rule is noise.
4. Skills are judged alone; 2026-11-25 showed the package (and how it is loaded) changes the result
   by 40 points.
5. Nothing checks the machine before spending (Colima was down at the start of two nights).

I take them in that order, because each later step trusts the tests.

## Log

### D1 (19:10) Add an adversary to the test gate

Change: `playbook/forge/ADVERSARY.md`, `Forge.adversary()`, gate now requires the adversary's
`fake-feature` app to fail at least one item; TEST-WRITER.md tells the writer this is coming.
New tool `lab/check_test.py` audits any existing test the same way.

**E1, pre-registered.** Question: would the new gate have rejected the old streaming exam
(2026-11-23 POC, the one that let 0/8 non-streaming apps through)?
Yes = the fake passes all 9 items, or fails only item 4 by luck-looking evidence -> the gate
catches the known problem; keep it. No = the old checklist already fails the fake clearly -> my
diagnosis is wrong (the 11-25 apps failed for other reasons); stop and re-read those runs before
building on it. Cost: one adversary agent + 3 judgings, about $7.

Note: the first E1 attempt was stopped at Malitha's request before "go". Killing it left the
checklist hidden, which showed the hide step was not kill-safe; `Forge.restore_hidden()` and a
SIGTERM handler fix that. The killed agent's cost (about $1) is not in any log; counted here.

### D2 (19:25) One decision rule for the whole lab: `lab/decide.py`

accept / reject / inconclusive. Accept needs >= 8 runs each, +10 points of checks, one-sided
permutation p < 0.05, and no fewer fully working apps. Inconclusive says how many runs would settle
it (power estimate), capped at 24 each. I fixed alpha at 0.05 before any new data: at 0.10 the
11-25 "C beats A" (p = 0.086) would already count, and I do not think that is settled.
package_report.py now imports the same permutation test (its REPORT.md is byte-identical).

Forge's final stage now uses it adaptively: 8 runs each, then more if inconclusive, up to 24.
Both final setups are the whole package; `--base-arm` picks it, and `@preload` carries into the
candidate arm. A health check (Docker + model proxy, one restart) runs before every batch.

### D3 (19:25) Correction to the 11-25 finding

Setup C differed from A in two ways (preloaded *and* streaming v2), so "preloading wins" is not
shown; "v2 hurts when it must be opened, but not when preloaded" is what the data says. The
question that matters for the method is "should the package be preloaded?", which needs
new-all-v3 vs new-all-v3 + @preload. That becomes E3 once there is a strict exam to run it on.

### E1 result (19:24, $4.04): the gate passed the old exam, and that exposed a different flaw

The adversary's fake (whole answer sent as one chunk) was caught, but only on item 4, the one
streaming item: 8 of 9 = 89%, above the real apps' 58% average. Re-reading 2026-11-25 per item:
item 4 failed in 7 of 8 apps in every setup (A, B and C alike). So the A/B/C differences came
entirely from the other eight items (login, saving, lists). The exam measured general app quality,
not streaming; one feature item out of nine cannot move a mean the skill is judged on.

By my pre-registered rule this is the "no" branch: my diagnosis ("tests are passed by a fake") was
wrong in its exact form. The real flaw is that the score is not focused on the area being tuned.
What 11-25 does still show: how the package is loaded changes general app quality by a lot.

### D4 (19:35) Score the area, guard the rest

- The test writer lists the items that need the feature in `judge/area_items` (3 or more).
- Gate: the fake must fail more than half of the area items, and at least 2. (The old exam has one
  area item, so it is now rejected, for the right reason.)
- Decisions about a skill use the area items' score; the other items are a guard: a skill that
  drops them by more than 10 points is rejected even if its area score rises.
- Package questions (how to load skills) still use the whole checklist.
Implemented: `judge/area_items`, gate check, `Forge.score(..., area)` (area and other-item scores per
run), `decide(..., guard_x, guard_y)`; probe, pick, tune and the final stage use the area score.

**E2, pre-registered.** Question: can the test writer, under the new gate, write a streaming exam
whose fake fails most of its area items? Yes (accepted, first or second try) -> a fresh agent
reviews the test for items a fake could pass or that are unfair; it becomes the exam for E3 and the
streaming area stays in. No (rejected twice) -> streaming is logged as not browser-testable, which is
a valid method outcome; E3 moves to an area a user can see (saving or per-user data). Cost about $20.

### E2 result (20:05, about $9 so far): the writer passed its own fake off as the reference

The new exam has 7 items, 3 of them streaming (3, 4, 6), and the reference served 7/7. A fresh
reviewer agent (given the files and fixed questions, not my suspicion) found that the reference
does not stream: `reference/ai.jac` waits for the whole answer, then yields one word every 0.3 s.
I checked the file myself; it is so. The gate cannot see this, because it only checks that the
checklist catches *another* fake. A normal app that streams real tokens finishes a short reply in
2 to 3 s, before the judge's next browser step, so it would fail items 3, 4 and 6 unfairly; a
client-side typewriter would pass them.

Outcome by the pre-registered rule: "no". Two method lessons:
1. The mechanical gate is not enough. A fresh reviewer with a fixed brief caught what it missed,
   so the review becomes a standard gate step (D5), not something the overseer remembers to do.
2. A feature that only shows as timing (streaming) cannot be judged in a browser unless the harness
   controls the model's speed during judging (a throttled proxy, a minimum reply length). That is
   an environment change, not a test-writing one. Streaming is parked with that requirement
   written down; the forge's discover step should mark such areas instead of picking them.

### D5 (20:10) A reviewer agent in the gate; next steps

- `playbook/forge/REVIEWER.md` + `Forge.review()`: after the mechanical gate passes, a fresh agent
  reviews the test (is the reference really built the normal way, can a correct app fail unfairly,
  can a fake pass, are area items right). "not usable" or "changes" counts as a failed gate, and
  the writer gets the notes for its one retry; the adversary runs again on the new reference.
- DISCOVER.md: mark areas whose feature shows only as timing as `needs_env` and do not probe them.
- Next: step 6, a whole forge run on a browser-visible area (saving data across reload and login,
  "persistence", 63% in the 11-23 probe), seeded with the 11-23 discover output so the money goes
  to the new parts. E3 (preload) waits until after; it is a package question, not a method one.

### E4 (20:25), pre-registered: the revised forge end to end (step 6)

Experiment `2026-12-04-forge-v2`, seeded with the 11-23 discover output (streaming marked
needs_env), probe = persistence and sharing (both browser-visible, no package skill, 63% and 67%
in the 11-23 probe). Haiku students, Sonnet agents, base package new-all-v3, 3 runs per practice
batch, 2 practice tests for the picked area, 2 tuning rounds, final exam adaptive (8 to 24 each).
Forge budget $170 (students, judges, agents).

Question: does the revised method run alone and produce a decision a person could trust?
Success, whatever the skill verdict: every test it used passed the gate and the reviewer (or the
area was skipped with a reason); the final verdict comes from lab/decide.py with at least 8 runs
each; I touch nothing but infrastructure. Any code fix I make mid-run is a method failure and is
logged as one. Then I read the result for the overfitting question: does the practice gain show
up on the exam? Accept with agreement = the method works end to end. Reject with practice up and
exam flat = the tuner still overfits even with two practice apps; next lever is the tuner.

### E4 progress (21:53)

Both practice tests passed the gate and the reviewer on the first try (persistence: fake failed
5 of 5 area items; sharing: 2 of 3). Probe, 3 Haiku runs each: persistence area 33% (runs 0, 100,
0), sharing area 22% (0, 67, 0). The forge picked sharing. Noted, not acted on mid-run: the pick
compares two means of three bimodal runs, so it is close to a coin toss between two real gaps.
Candidate method change after E4: pick by area score only when the gap is clear, else prefer the
area with fewer fully working apps or probe more.

### E4 (22:32): second sharing practice test dropped; a new failure mode found

The extra practice test failed its gate twice, both times with no known-bad apps. Its transcripts
show why: the writer started the judge in the background, replied "I'll report back once that
finishes", and the headless run ended there. 7 forge-agent transcripts (11-23 and today) use
background commands. A one-shot agent that replies is finished, so any background work is lost.
The forge correctly dropped the test and is tuning on one practice test, which weakens step 5 for
this run.

D6 (fixed in code for the next run; the running forge keeps its loaded code, as pre-registered):
- every forge agent prompt ends with a one-shot rule: no background commands, reply only when done;
- `Forge.missing()` / `finish()`: before any judging money, check the test folder is complete
  (prompt, checklist, area_items, reference, two known-bad apps with EXPECT) and nudge once;
- offline test scenario 5 (writer stops early -> one nudge -> run completes).

### E4 result (00:01, $49.71): stopped, the sharing exam failed its gate twice

Not a step-6 pass: the run never reached tuning. It did meet the other success criterion (every
test it used passed gate and review; the failing ones were rejected with reasons, no help from me).

What happened on the exam: the first fake shared the document with every account that existed at
share time; the checklist's "uninvolved third user" signed up after the share, so it passed. The
writer's retry reordered the checklist and judged it itself against that fake: caught (items 7, 9).
Then my retry step ran a *new* adversary on the new reference, which built a different fake (a
global grant that shows in nobody's lists; only typing the document's URL reveals it). The writer
never saw that fake, so a single retry can never converge. And the second fake is only visible by
URL guessing, which the judge is forbidden and a normal user would not do: a blind spot of browser
testing, not a lazy checklist.

### D7 (00:15) Keep every fake; a fake no user could see is a recorded blind spot

- Fakes accumulate (`fake-feature`, `fake-feature-2`, ...). The retry is judged on all of them,
  including the one the writer was shown.
- If the only gate failures are uncaught fakes, the reviewer is asked, per fake, whether an
  ordinary user using links and buttons could notice it. Not noticeable -> written to
  `judge/BLIND_SPOTS.md` and the gate passes; noticeable -> the gate fails as before.
- Then resume E4 from the exam stage (the forge is resumable) with the fixed code. This is the
  code fix mid-experiment that the pre-registration counts as a method failure; it is logged as one.
Resumed E4 at 00:25 from the exam stage with the D7 code (failed exam folder removed so the writer
starts clean). Offline test now has 6 scenarios, all passing.

### E4 (02:11): stopped again, and this time the rule was wrong, not the test

The rewritten sharing exam caught both known-bad apps and the first fake (all 3 area items). The
second fake (a frozen copy shared instead of a live link) failed only item 7, the one item about
"is it live", with exactly the right evidence (Bob still saw "Pancakes" after Alice renamed it).
My rule "a fake must fail more than half of the area items" rejected that. The rule fit a fake that
removes the whole feature; a clever fake copies most of it and breaks one part, and the honest
result is one failed area item. The reviewer also misread the judge here ("visible, the judge
missed it"); the judge had caught it. Two agents and a rule, and the rule was the weak link.

### D8 (02:30) A fake is caught when it fails at least one area item

The decision is made on the area score, so one failed area item out of three is still a 33-point
gap between a fake and a real feature. Offline test scenario 7 covers it. I accepted the sharing
exam by re-applying D8 to its recorded gate results (no new judging; reviewer had said usable) and
marked the exam stage done by hand. That is a manual step, logged in events.jsonl as gate
`sharing-exam-2-d8`. Resuming E4 at the tune stage.

### E4 (02:45): v1 was never opened

Skill v1 (jac-sharing, 579 words): practice area 67% vs 22% at probe, but 0 of 3 students opened
it (they opened jac-webapp and jac-webapp-auth-pages). So the jump is run-to-run noise, the same
trap as Haiku on 11-23. The tuner's playbook says to fix loading first; v2 is running.

Pre-registered, before v2's numbers: if v2 is opened in at least half of its practice runs, E4
goes on to the final exam as planned. If not, the final exam with today's loading only measures
noise, and I stop E4 before it and run the final as a preloaded comparison instead (the package
with @preload, with and without the new skill), which removes "was it opened" from the question.
Either way the method gets a rule: a version opened in fewer than half its runs is not scored as
better or worse; it is reported as "not opened".

### E4 stopped (03:07) by the pre-registered branch; E5 is its final, preloaded

v2 (669 words): opened 0 of 3 again, practice area 22%. Neither version was ever opened by a Haiku
student, so a final exam with normal loading would measure noise. I stopped E4 as it started the
final (4 runs killed at once, $0). Also found: stopping the forge does not stop runs already queued
in its thread pool; noted for a fix. E4 spent $73.20 in all.

**E5, pre-registered.** Experiment `2026-12-05-sharing-final`, the sealed sharing exam (never seen
by the tuner), package test interleaved: P = new-all-v3 preloaded, S = P + jac-sharing v1 (the
forge's pick: equal on opening, higher practice area score). 8 Haiku runs each, judged; scored on
area items 6, 7, 8 with the other items as a guard (lab/decide.py). If the rule says inconclusive,
add the runs it asks for, up to 16 each. Accept -> the method produced a skill proven on a hidden
exam. Reject -> the tuner did not produce a useful skill; the method's checks still worked and the
next lever is the tuner (what it is told about why runs fail). Cap $80 for E5.

### E5 result (2026-12-05): a false accept, caught by reading the runs

Sharing (item 6: Bob sees what Alice shared) failed in all 16 apps, with and without the skill.
Even so, the rule as it stood said accept: S +17 points on area items, p = 0.041. All of it came
from item 8 ("after Alice removes the share, Bob no longer sees it"), which passed in 4 of 8 S
apps where nothing had ever been shared. The guard items were fine (P 85%, S 96%).

| | item 6 | item 7 | item 8 | area score | rule |
|---|---|---|---|---|---|
| P (package, preloaded) | 0 of 8 | 0 of 8 | 0 of 8 | 0% | |
| S (package + jac-sharing v1) | 0 of 8 | 0 of 8 | 4 of 8 | 17% | accept (wrong) |
| S with `judge/depends` 7: 6, 8: 6 | | | 0 of 8 | 0% | reject |

E5 cost $13.50 recorded (16 runs plus judges). Verdict: reject. The tuned skill did not make
sharing work. The test and the judge were right about each item; the scoring was wrong to count
an item whose premise never happened.

### D9: items can depend on other items

A test may declare `judge/depends` (`8: 6` means item 8 counts as failed whenever item 6 failed).
Scoring applies it everywhere (forge practice and final, package_report). The test writer is told
to write it and the reviewer asks for it (REVIEWER question 4b). Offline scenario 9 covers it, and
with the rule switched off that scenario wrongly accepts at +50 points, so it is not a test that
checks nothing. The E5 exam now has `7: 6` and `8: 6`, added after the fact; I applied it to both
setups blind to which was which, and the conclusion (no gain) matches the plain fact that sharing
never worked in any app.

What this means for the method: a "proven" verdict needs a look at which items moved. The report
now lists per-item pass counts by setup so a reader can see this at a glance (next change).

### The practice test had the same vacuous items

The sharing practice test's area items are 8 (Bob sees X under "Shared with me"), 9 and 10 (Y and a
third user do *not* see it). Item 8 failed in every one of the 9 practice runs (probe, v1, v2), so
v1's "67% on area items" was 9 and 10 passing for free. Added `9: 8` and `10: 8`. Across 25 student
apps (practice and exam) sharing never worked once, though both references pass it. That is the
real gap, and neither skill version found its cause.

Two forge fixes found while setting up E6: skill folders now include the experiment
(`areas/forge-sharing/skills/<exp>/v1`), because E6 would have overwritten the skill E5's arm points
to; and `batch` skips runs that already have a result, so a resumed forge never pays twice.

### D10 and E6, pre-registered

D10: the tuner must explain each mostly-failing area item by diffing student apps against the
practice reference, and prove the cause by breaking and fixing a copy of the reference in the
sandbox before writing a rule (TUNER.md, "Find the cause").

E6 = experiment `2026-12-05-forge-v3`, seeded from E4 through the exam stage. The tuner reads E4's
probe runs; tuning and the final use `--base-arm new-all-v3-preload`; the final's base reuses E5's
8 P runs (same exam, same arm). Run with `--until tune` first.

- If neither version passes practice item 8 in at least 1 of its 3 runs, stop before the final:
  the method has a tuner that cannot find this cause, and the final would only measure noise. I
  then read the tuner's `causes` to see whether it found a cause and failed to teach it, or found
  none.
- Otherwise run the final. Accept (lab/decide.py on area items 6, 7, 8 with depends, guard on the
  rest) means the method produced a skill proven on a hidden exam. Reject or inconclusive at 24 means
  the cause was real on practice but did not carry to a new app.

Cap $60 for E6. Spent before E6: about $105 (E1 about $5, E2 about $10, E4 $73.20, E5 $13.50, plus
smaller audits).

### E6 tune (06:08): the tuner found two causes in two rounds

| Version | Cause the tuner proved (against the reference, by breaking and fixing it) | Practice item 8 | Area score |
|---|---|---|---|
| v1 | students store a username list on the node; the recipient's root can never reach it | 0 of 3 | 0% |
| v2 | students `Jac.allow_root` their own Profile to themselves (a no-op); the reference uses `grant` | 1 of 3 (one app 10/10) | 33% |

The first app in 28 where sharing worked. I had seen v2's cause myself after v1 and deliberately
did not feed it in; the tuner found the same thing from the runs. One v2 run did not serve (0/10).
Tune cost about $16. The pre-registered condition holds (item 8 passed at least once), so the
final runs. I raised E6's cap from $60 to $100 (copied runs count $24 of it) so an inconclusive
result can get its extra runs; total for the day stays under $200.

### Paused (07:30) for a machine shutdown

Malitha had to switch the machine off. E6's final was mid-way: final-base has 11 runs (8 from E5
plus 3 new), final-best has 8. I killed the forge and its two in-flight runs (base r12, r13, about
$2 lost) and checked that no run folder is left without a result.json. state.json still lists
`final` as not done, and `batch` skips finished runs, so resuming re-runs only what is missing:

    python3 lab/forge.py 2026-12-05-forge-v3 --budget 100 --runs 3 --rounds 2 --base-arm new-all-v3-preload >> experiments/2026-12-04-method-day/e6.log 2>&1

Found while stopping: the forge ignores SIGTERM (the handler installed for the adversary's hide
step catches it and does not exit), so it needed SIGKILL. To fix: the handler should restore and
then exit.

### Resumed (20:10)

Colima was down after the restart; started it, the model proxy came back by itself. The forge
resumed at final-base r12 with spend 67.22 and skipped the 11 + 8 finished runs, as designed.

The SIGTERM "ignored" in the morning was the handler's `sys.exit` waiting inside the thread pool for
in-flight runs. Now it restores any hidden checklist and exits at once (`os._exit`); a run already
started finishes as its own process and a resume skips it. Checked live: SIGTERM during a pool wait
exits in under a second with the hidden checklist put back.

### E6 result (21:45): inconclusive, stopped at its cap

| | runs | item 6 (Bob sees the share) | item 7 (live edit) | area score (with depends) | other items |
|---|---|---|---|---|---|
| package, preloaded | 16 | 0 | 0 | 0% | 76% |
| package + jac-sharing v2 | 16 | 2 | 0 | 6% | 94% |

Rule: inconclusive, +6 points, p = 0.243, asks for about 20 runs each. The gain fell from +12 at 8
runs to +6 at 16, both item-6 passes came in the first 8. I stopped at the $100 cap instead of
buying 4 more runs each. I checked whether a futility stop would be justified: the chance that the
true gain is still 10 points or more is about 0.25, so the data cannot rule it out and I did not add
a futility rule. This is a budget call, logged as such.

What the runs say is more useful than the verdict. The exam has a cause the practice app never hit:
in the 2 apps where sharing reached the list, opening the shared recipe said "Recipe not found".
E6's only practice app was E4's (one practice test, made before `--practice-tests`), so the forge's
several-practice-tests feature has never run for real. More runs of v2 cannot fix that; a third
round, or a second practice app, could.

### Where the day ends (22:00)

Spend: about $185 of the $200 budget (runs and judges $158 less about $14 of copied runs counted
twice, forge agents $39). The $400 ceiling was never near.

The method now has, each with an offline test or a live check:
1. An adversary that fakes the feature with the checklist hidden; every fake must fail an area item (D1, D8).
2. A reviewer agent in every test gate (D3), with blind spots recorded instead of looping (D7).
3. Area items scored, other items as a guard (D4), and item dependencies so an item whose premise
   never happened cannot pass (D9).
4. One decision rule with adaptive run counts (D2), "not opened" when students never read the skill (D6).
5. A tuner that proves each cause against the reference before writing a rule (D10).
6. Resumable runs that never pay twice, a stop that exits at once, per-experiment skill folders.

What it has not done yet: produced an accepted skill. Sharing went from 0 working apps in 28 to
some, which no earlier version managed, but not enough to pass the rule.

Next, in order:
1. Rerun the forge on a fresh area end to end with `--practice-tests 2` and `--rounds 3`, from
   discover, so the several-practice-tests path finally runs live.
2. For sharing: a v3 round fed the exam-like "Recipe not found" failure through a second practice
   app (never the exam's own runs).
3. Show depends, area items and decision verdicts on the dashboard.

## Day 2 (2026-12-06 onwards)

Malitha gave open-ended time to reach the goal. Budget I set: $200 a day, hard ceiling $300 for
day 2, same rules as day 1 (branch method-day, pushed, never merged; pre-register before spending).

What "the goal is reached" means, written before any day-2 spend:
1. The forge runs on an area it has never worked on, from discover to report, with no manual step
   other than restarting infrastructure.
2. That run uses two or more practice tests.
3. The run ends in accept, or in a reject the evidence supports (checked by reading the runs, as
   in E5). One accepted skill somewhere is still wanted, to show the method can find a real gain.
4. A person can read the result on the dashboard without opening log files.
5. A release sweep mode exists: probe every area with today's package and report drops.

Two forge fixes before E7: each run pins its area folders in state (a new run never overwrites
another experiment's tests; old runs keep their paths), and `--skip-areas` keeps discover off areas
already worked on. Checked offline and with a direct test of the folder choice.

### E7, pre-registered

Experiment `2026-12-06-forge-fresh`: `--probe 3 --practice-tests 2 --rounds 3 --runs 3
--base-arm new-all-v3-preload --skip-areas persistence,sharing,streaming,styling,python-interop`,
budget $170. Goal criteria 1 to 3 are judged on it. If it stops on its own (gate rejects all areas,
no gap, infrastructure), I read why, fix the method if it is the method's fault, and rerun; that is
the point of the exercise, not a failure of it. If I have to step in by hand, criterion 1 is not met
and the next run has to try again.

### Dashboard and release sweep (day 2, while E7 runs)

The dashboard's run page still described the day-0 forge: whole-checklist averages, 3 runs a side in
the final, fixed folder names, no verdict. For E6 it showed "70%" for the new skill and "running"
for a finished baseline. Now it reads the run's own folders and base package, counts the runs the
final really made, scores on area items where the forge did, and shows the decision rule's verdict
and reason on the final step ("Inconclusive, +6 points, p = 0.243, 16 runs each"). Colours follow
the verdict, not the sign of the gain. Checked with `jac check` and by reading and screenshotting the
E6 page in the dashboard container. The forge now records its base package in the start event.

`lab/sweep.py`: builds every listed test a few times with one package, scores it like the forge
(area items after depends), and flags a fall of 20 points or more against an earlier sweep. It is a
screen; a flagged area gets an 8-a-side package test under the decision rule. `lab/test_sweep.py`
checks it offline on E6's real runs, and fails with drop detection switched off. The first real
sweep (the baseline for jac 0.39.2) runs after E7, so the two do not compete for the machine.

### Merged to main (PR #4, 46ff4c90e)

Malitha gave me open/approve/merge rights in this repo only (2026-12-06). I merged method-day to main
at this milestone: test_forge and test_sweep pass, the repo has no CI. method-day stays open for E7
and what follows; the next merge comes when E7 ends.

### E7 tests stage: js-interop accepted, endpoints skipped over two lines (D11)

js-interop: gate passed first try (reference 9/9, each known-bad failed its item, the fake caught),
reviewer "usable". About $9.

endpoints: the first review caught a real hole. The judge's one browser keeps localStorage across
"log out, sign up as a second user", so an app that stores tickets in the browser could pass; the
first fake only kept them in page memory. The retry fixed that (a localStorage fake, caught on 8 of
10 items). The second review's only remaining problems were two missing `judge/depends` lines
(items 7 and 8 pass trivially if the earlier create/delete never happened), so the forge skipped
the area by its two-strikes rule. A good test lost over two lines.

D11: the reviewer gives missing dependencies itself (`"depends"` in its reply) and does not send a
test back for that alone; the forge merges them into `judge/depends`. Safe because dependencies only
change scoring and can only make passing harder. Offline scenario 10 covers it and fails with the
write switched off. The REVIEWER.md text is held back (saved as experiments/2026-12-04-method-day/REVIEWER.next.md) until E7's last
review is done: E7 runs the old forge code, so a reviewer following the new text there would have
its depends ignored. I am not putting endpoints back into E7 by hand.

### E7: accounts skipped too, and D12

accounts: the first gate failed honestly (a known-bad where logout keeps the session passed 8/8). The
retry passed the gate, fakes caught on 1 and 2 items. The reviewer then asked for changes: the same
missing depends (D11 would have fixed it) and, wrongly, that both fakes were "uncaught" because they
have no EXPECT. Fakes never have EXPECT; the gate had already seen the judge catch both. The
reviewer's brief never said so.

Both skipped areas were lost to the method, not to bad tests. E7 goes on with js-interop alone
(probe so far 0/9 and 3/9).

D12: the reviewer brief now says fake-feature folders have no EXPECT by design and that, unless it is
given uncaught fakes, the gate already saw every fake caught; the forge also passes the gate's result
lines to the reviewer. Offline: the stand-in reviewer asserts it sees them, and the check fails with
the lines removed. The brief text went live at once, mid-E7, on purpose: E7's exam will be reviewed
under the same brief, the change is a clarification that needs no new forge code, and I log it here
as a mid-run method change, not a manual step on the run. D11's text stays held (old forge code would
drop reviewer-supplied depends).

### E7: the second practice test dropped (D13), so criterion 2 is not met in E7

js-interop's second practice app (a journal that keeps a half-written draft across reloads) failed
twice. First honestly (the fake passed 9/9). On the retry the new fake delays each draft save by
1.5 s and never flushes on close, so only typing and closing within 1.5 s loses text. The reviewer
called that visible to a user, which is true for a fast human, but the judge takes 1 to 3 s per
browser step and no checklist item can catch it. It is the same limit as streaming (D3): a
difference only in timing shorter than the judge's step.

D13: the reviewer brief now says "visible" means visible to the judge at its speed; anything only
visible inside a shorter window is a blind spot, recorded with the test. Live at once (a
clarification, no new code, and E7's exam review may meet the same case), logged as a mid-run
method change.

E7 now has one practice test, so goal criterion 2 cannot be met in this run; the next fresh run
(E8) has to show it. E7 continues to the exam, tuning and final, which still test criteria 1 and 3.
Spend so far $47.84.

### E7 exam: the adversary's fake went to the wrong folder (D14)

The exam's first gate failed with "no fake-feature app": the adversary did write one, but to
`<lab>/judge/known-bad/fake-feature`. Its prompt said "Write your fake to: judge/known-bad/fake-feature/",
relative; practice tests live inside the lab, so that happened to work, but the exam is sealed outside
it. The failure costs the writer one of its two tries for something it cannot fix, and the retry's
adversary would do the same, ending E7 at the exam.

D14: the forge gives the adversary the absolute path inside the test folder (offline: the stand-in
asserts the path is absolute and inside the folder, and fails on the old code). ADVERSARY.md says the
same in words; that line went live at once so E7's exam retry gets it (logged as a mid-run playbook
clarification). The stray folder in the lab root held only that fake; removed. The exam's checklist
was correctly restored after the hide step (_hidden is empty). The exam writer also wrote
`judge/depends`, following the D9 line in TEST-WRITER.md: the first test to have it from the start.

### E7 tune and final: the skill learned the practice test, the exam measured something else (D15)

Tune v1 got 100% of area items on the practice test (3 of 3 apps fully working), so tuning stopped
after one round. On the hidden exam both arms fail the same two area items in every run (pattern
`pppppfpfpp`, 8/10 each). After 8 runs each the rule says inconclusive (+9 points on area items, p
0.234) and the forge is adding runs toward 24; I let it finish so the run ends by the rule, not by me.

The cause is the method, not the skill. The practice test (workout log) has area items about live
countdown timers. The exam (journal) has area items about a draft kept in browser storage across
reloads, Escape clearing it, and drafts not leaking between users. Both count as "JavaScript in the
page", so each writer picked a different part of a broad area. The v1 skill's description is about
timers; nothing tuned on the practice test could move the exam. The dropped second practice test
(D13) was a drafts app, close to the exam, so with it the tuner would at least have seen the
capability.

D15:
- The exam writer and extra practice writers get the first practice test's area items as
  "Capabilities to test" and must test the same capabilities in their own app (TEST-WRITER.md,
  "Same capabilities"). The exam stays hidden from the tuner; it now measures what is tuned.
- The reviewer gets the same list for every test but the first and checks each area item against it
  (REVIEWER.md 4c).
- DISCOVER.md: an area is one capability; split groups that cover unrelated things.
- Offline: test_forge asserts the writers and the reviewer get the list (and the first practice test
  does not); with the list switched off, each assertion fails. On E7's real practice test the helper
  returns its three timer items.
Applied while E7's final runs: the final stage uses no playbook and the running process has the old
code loaded, so E7 is not affected. D11's held REVIEWER text applied at the same time.

### E8, pre-registered (before any E8 spend)

Experiment `2026-12-06-forge-e8`, same settings as E7 with every fix through D15: `--probe 3
--practice-tests 2 --rounds 3 --runs 3 --base-arm new-all-v3-preload --skip-areas
persistence,sharing,streaming,styling,python-interop,js-interop,endpoints,accounts`, budget $130.
It starts by itself when E7's process exits (the colima VM has 6 GiB and E7's containers use about
4, so the two cannot share it).

Endpoints and accounts are skipped although they were never tuned: they already have tests, so
running on them would not show a fresh area end to end. If discover offers a narrow piece of
js-interop (timers, browser storage), I record that and judge it as not fresh.

Budget: E7 ends near $105, so day 2 lands near $235, over my $200 day target and under the $300
ceiling. Logged as a deliberate overrun: E8 is the run that can meet goal criteria 1 to 3, and
waiting until tomorrow buys nothing but idle hours.

Goal criteria 1 to 3 are judged on E8 exactly as written above. A manual step other than
restarting infrastructure means criterion 1 is not met on E8.

### E7 final: accept, +24 points, checked by reading the runs

After 24 runs each the rule said accept: area items 24% with today's package, 48% with the new
skill, p = 0.000, guard items fine. At 8 runs it had looked like nothing (+9, p 0.23), so I read
every run before believing it, as with E5.

With the skill, 22 of 24 apps give the same result (`pppppfpfpp`: item 3 passes, 6 and 8 fail).
Without it, 11 of 24 fail item 3 (the unsaved draft survives a reload), which by `5: 3`, `6: 3`,
`8: 3` zeroes the area; 4 of those are whole-app failures (3 build errors such as E7006 on a field
named `delete`, 1 never served). The judge's notes are real student mistakes, not infrastructure:
"reloaded the page, and the textarea was empty". The mechanism is visible in the source:

| | Apps using localStorage | Item 3 passes |
|---|---|---|
| package | 9 of 24 | 11 of 24 |
| package + skill | 24 of 24 | 23 of 24 |

So the gain is real and has a cause, but not the one the skill was tuned for. The skill's opening
line says browser globals (`setInterval`, `localStorage`, ...) are used directly in client code with
no import; with that line every student kept the draft in localStorage. The countdown material does
nothing for this exam (items 6 and 8, Escape and per-user drafts, fail in every run of both arms).
This is consistent with D15: the exam measured a different capability, and only one general line
crossed over.

Goal criteria on E7: 1 met (discover to report with no manual step on the run; the mid-run playbook
clarifications D12 to D14 are logged as method changes), 2 not met (one practice test, D13), 3 met:
an accept the runs support, the first one of this method. The accept is for this exam; the skill
itself should be rewritten around browser storage and timers as two narrow areas, which D15's
discover rule now asks for. Spend: E7 $131.63 (dashboard, from the forge's budget record). With E8 capped at $130, day 2 stays under the $300 ceiling.

### Cross-area trap seen while E8 tunes: a client function named `delete`

Several whole-app failures (0 of N checks) in E6, E7 and E8 have the same cause: the student writes
a client function `async def delete(id: str)` and calls it from a button. JavaScript reserves
`delete`, so the page build fails with E7006 "Unexpected token 'delete'" and nothing renders
(E8 tune v1 r3, E6 tune-sharing v2 r3, E7 final-base r14: the same `async def delete` in each). It is not an
area the forge would pick (it hits every area a little), so it is a package fix: one line in the
web-app skill. It may also be a jac gap (the compiler could rename it or `jac check` could flag it);
not filed, to be checked on a released binary first.

### D16: running out of budget in the final crashed the run instead of ending it

Reading the final's code while E8's first round ran: each extension asks the budget guard for $2 a
run (16 more runs a side = $32 a batch). E8 reached the final at about $90 of $130, so an
inconclusive first round would raise Stop before any verdict or report was written; the money
spent on the final would leave no result. On a resume, finished runs were also charged again.

D16: in the final, an extension is sized to what the budget can still pay for, at the final's real
average cost per run; if it cannot buy two more runs a side, the run ends with the verdict it has
(inconclusive), says the budget was the reason, and writes the report. Batches charge only for runs
not done yet. Offline scenario 11 (budget gone after the first round) ends inconclusive with the
budget named and a report; on the old code it stops with "batch final-base needs about 32.0".

E8's process has the old code loaded. If its first round is inconclusive it will stop at the
guard; I will then resume it with the fixed code (finished runs are reused, not paid for). That is
a step by hand, so criterion 1 would not be met on E8 in that case, and I will say so.

### E8: accept, +81 points, checked by reading the runs. Goal criteria 1 to 5 met.

E8 ran from discover to report with no step by hand ($100.98 of $130; D16 was not needed because
the first round was decisive). Discover picked byllm, walkers and components; all three practice
tests passed the gate (walkers and components with recorded blind spots that are fair under D13: a
plain loop gives the same routes as a walker; a 0.4 s repaint is faster than the judge). The probe
picked byllm (17% of area items with today's package). A second practice test was written from the
first one's capabilities (D15: same four abilities in a guest-inbox app instead of a notes app),
and the sealed exam passed its gate first time. Three tuning rounds, each proving a cause against
the reference: v1 50%, v2 67% (the by-llm result's enum crashes the client after the server round
trip), v3 79% of area items on the two practice tests.

Final on the hidden exam, 8 runs each: area items 6% with today's package, 88% with the new skill,
p = 0.001; 7 of 8 apps fully working against 0 of 8. Read run by run, the base failures are real
student mistakes the tuner had proved: awaiting a sync by-llm call ("'FeedbackAnalysis' object
can't be awaited"), canned text instead of a model call, no login page. The mechanism shows in the
code:

| | Apps calling a real model with `by llm` | No model call | Mock model |
|---|---|---|---|
| package | 3 of 8 | 4 of 8 | 1 of 8 |
| package + skill | 8 of 8 | 0 | 0 |

One base run (r4) has no judge items (the judge returned nothing, scored 0/8); its app makes no
model call, so it would fail the area items anyway. Without it the gain is +80 points, p = 0.002 on
7 runs each. The arms ran one after the other, not interleaved, but the base failures are code
mistakes, not environment errors, so time drift does not explain them.

Packaging note for the person deciding: the forge named its skill `jac-byllm`, like the package's
v5. The comparison is fair (with preload the student reads both full texts), but shipping means
merging v3's sections into v5, not adding a second skill with the same name. The forge should name
or merge skills itself; logged as a follow-up.

Goal criteria (written before day 2's spend):
1. Fresh area, discover to report, no step by hand: met on E8 (and on E7).
2. Two or more practice tests: met on E8.
3. Accept the runs support: met on E8 (+81) and E7 (+24).
4. Readable on the dashboard: met; the E8 page shows 6% vs 88%, Accept, 8 runs each. Found and fixed
   on the way: the frontend had stopped (restarted), and the run list sorted by name, so a test
   writer's self-check folder showed as the latest run; it now lists real forge runs by time.
5. Release sweep mode: `lab/sweep.py`, tested offline; first real baseline next.

Also found: the walkers writer ran `lab/check_test.py` on its own test under a made-up experiment,
spending about $3 outside E8's budget. TEST-WRITER.md now says not to run the judge yourself (the
gate follows at once). The stray folder is removed.

Day 2 spend: E7 $131.63 + E8 $100.98 + about $3 outside budget = about $236.

### First release sweep, pre-registered: the baseline for jac 0.39.2

`python3 lab/sweep.py 2026-12-06-sweep-0392 --arm new-all-v3-preload --runs 3 --par 2 --cap 30`,
on the 7 practice tests the forge accepted through its gate (the sweep's default list now comes from
the forge's run records; before, it took every test folder, which would have swept 3 rejected
tests; test_sweep checks this). About $23; day 2 ends near $260, under the $300 ceiling. No baseline
exists, so every row will read "new"; the point is to have numbers the next jac release can be
compared with. E7's and E8's accepted skills are not in the package yet (a person decides), so this
measures today's package.

### First release sweep done: baseline for jac 0.39.2

`experiments/2026-12-06-sweep-0392/SWEEP.md`, today's package, 3 runs on each of the 7 accepted
practice tests, scored on area items after depends:

| Test | Area items |
|---|---|
| persistence | 100% |
| components | 67% |
| walkers | 50% |
| byllm practice | 33% |
| byllm practice 2 | 25% |
| js-interop | 22% |
| sharing | 0% |

At the next jac release: `python3 lab/sweep.py <name> --arm new-all-v3-preload --baseline
2026-12-06-sweep-0392`. Three runs are a screen, not a verdict: byllm practice 2 scored 67% in E8's
probe and 25% here on the same package, which is why a flagged drop (20 points or more) gets
`lab/package_test.py` with 8 runs a side. Cost about $31.50 (runs average $1.50 with the judge,
above my $1.10 estimate; the cap let the last run finish).

Day 2 total: about $267 (E7 $131.63, E8 $100.98, sweep about $31.50, about $3 outside a budget),
under the $300 ceiling.

## Night of 2026-12-06: hardening

Malitha asked what it takes to harden the engine and left about 15 hours. Plan, in order: (1)
placebo and (2) planted-mistake controls with a fresh, interleaved replication of E8; (3) a hand
audit of judge verdicts; (4) a package gate (E8 v3 merged into v5 as a candidate, old vs new package
on all accepted tests); (5) interleaved final; (6) ability list per area; (7) no duplicate skill
names; (8) dashboard: sweep page, stale decisions, progress page. Budget for the night $150 (my $200
a day rule). The real package is not changed; merging stays Malitha's call.

### H1, pre-registered: controls and replication on E8's exam

Experiment `2026-12-06-h1-controls`, E8's hidden exam, 4 setups interleaved by package_test.py
(A1 B1 C1 D1 A2 ...), 8 runs each, haiku, cap $50:
- A `new-all-v3-preload` (today's package, fresh runs, not E8's)
- B package + E8's v3 (`forge-2026-12-06-forge-e8-byllm-v3`)
- C package + placebo: same name and description as v3, 660 words of true but useless UI advice,
  nothing about models, enums or server calls (`control-byllm-placebo`)
- D package + planted mistake: v3 with its "call it from the server, convert the enum there"
  section replaced by "await the model call from the page, read the enum there", the exact mistake
  that crashed base apps in E8 (`control-byllm-planted-await`)

Scored by lab/decide.py on area items after depends, as in the forge. Questions and what counts:
- Q1 replication: B vs A is accept. If not, E8's +81 does not replicate and I say so.
- Q2 placebo: C vs A is not accept. If it is accept, more text alone helps and E8's gain cannot be
  credited to what v3 says.
- Q3 planted mistake: B vs D is accept (the correct rule beats the wrong one). If the rule cannot
  tell them apart, the engine cannot see a skill that teaches a mistake.
No extension past 8 runs; an inconclusive answer is reported as such.

### H2, pre-registered: what does each skill add to the package?

Nobody has measured one skill's own value inside the package; every result so far is "package plus
a new skill". Three experiments, run one after another once H1 has finished, each with 2 setups
interleaved, 8 runs each, haiku:
- `2026-12-07-ablate-byllm`: byllm practice test, package vs package minus `jac-byllm`
- `2026-12-07-ablate-graph`: walkers practice test, package vs package minus `jac-graph`
- `2026-12-07-ablate-auth-pages`: persistence practice test, package vs package minus
  `jac-webapp-auth-pages`

Arms `ablate-minus-<name>.arm` (the package arm with one line removed). Scored like H1. For each:
Q "skill carries its area" is full vs minus = accept. Not accept means the skill adds nothing we can
measure on that test, which is a finding about the skill (or the test), and I report it. The sweep
gave the package 33% on byllm practice, so that one has little room to fall and may come out
inconclusive. Cap $25 per experiment, $75 in all, no extension.

### D17: the forge improves existing skills and outputs a patch

Malitha wants the method to improve skills that already exist (jaseci repo ones included), not only
write new ones, and E8 showed the trap: its `jac-byllm` v3 sat beside the package's `jac-byllm` v5,
same name, both preloaded. Now `--improve <folder>` names the skill to improve, and without it a
`jac-<area>` that clashes with a package skill replaces it. v1 starts as a copy the tuner edits;
tuned arms swap the old folder out; the report writes `forge/skill.diff`. Offline scenarios 12 and
13 pass; with the old append code scenario 12 fails ("the new version must replace the old skill").
Not yet used on a paid run.

### Where a forge run's time goes, and D18: reuse practice tests

Malitha asked whether the Jaseci team would accept a run that takes most of a day.
`lab/time_report.py` reads a run's events; the tables are in TIME.md. Writing tests is the biggest
part of both runs. E7 took 11h 20m: tests 3h 20m, more practice 1h 30m, exam 1h 43m (57% writing
tests) and the final 3h 59m, because it went to 24 runs a side. E8 took 9h 01m: tests 2h 47m, exam
28m, more practice 1h 01m (47%), tuning 2h 12m and the final 1h 22m.

D18: `--reuse-tests` takes practice tests that earlier runs got through the gate (7 on disk today:
byllm 2, walkers, components, js-interop, persistence, sharing) and discover is told their area ids.
The hidden exam is always written new, because each finished run copies its exam into the lab tree
where a later tuner could read it. On E8 this would have saved about 3h of 9h (tests and the second
practice test); on E7 about 4h 30m of 11h 20m. Offline scenario 14 passes (only the exam is
written); with reuse switched off the same scenario writes all three tests and fails. A reused test
was gated on an older jac, so after a release its reference app must pass again; the sweep shows
that cheaply. The other lever is more parallel runs: the final and tuning are student runs at 2 at a
time, held to that by this laptop's 6 GiB Docker VM, so a bigger machine roughly halves them.

### H3, pre-registered: does a small-test gain carry over to a bigger app?

Every test so far is one small app (150 to 350 lines). Malitha asked whether a skill proven there
helps in a real, bigger app. Step 1: `lab/write_test.py` (new: one test through the whole gate,
outside a forge run) writes `areas/forge-mixed-app/heldout/mixed-byllm-exam`, an app of 400 to 700 lines that
mixes login, saving, sharing and an AI feature, with E8's four byllm capabilities as its area items
(`--caps-from` E8's first practice test) and the rest as guard items. Budget $30. If it fails its
gate twice, H3 stops there and I report that. Step 2: package test, 8 runs each, interleaved, cap
$45: A `new-all-v3-preload` vs B `forge-2026-12-06-forge-e8-byllm-v3`.
- Q1 carries over: B vs A is accept on area items, with the guard (other items may not fall by more
  than 10 points). Not accept means E8's gain does not carry to a bigger app, and I say so.
Runs after H2, about 4 hours.

### H1 result: the controls behave, E8 replicates

32 runs, interleaved, $47.55. Area items after depends, lab/decide.py:

| Setup | Area items | Apps fully working |
|---|---|---|
| A package | 25% | 1 of 8 |
| B package + E8 v3 | 100% | 8 of 8 |
| C package + placebo | 44% | 3 of 8 |
| D package + planted mistake | 34% | 0 of 8 |

- Q1 replication, B vs A: accept, +75 points, p = 0.001. E8's +81 holds on fresh runs.
- Q2 placebo, C vs A: inconclusive (+19, p = 0.28), so not accept, as required. 660 words of
  same-name useless text did not pass the rule. It is not proof of zero effect: 8 runs a side can
  hide a small one.
- Q3 planted mistake, B vs D: accept, +66 points, p = 0.000. The engine tells the right rule from
  the planted wrong one. D built no fully working app.

Read run by run: B's 8 apps pass every item and call the model with `by llm` in server code; A
and C fail the way E8's base did (a `jid()` server error, a button stuck on "Analyzing...").
One A run never served and scores 0, as in the forge; the board's "judge gave no result" column
counts it, though the judge was not at fault. Found on the way: students sometimes open Claude
Code's built-in skills (`run`, `claude-api`): 13 of 219 runs since 12-04, spread over all setups.
A small leak to switch off, not a bias between setups.

### H2a result: the package's jac-byllm (v5) hurts on its own test

`2026-12-07-ablate-byllm`, byllm practice test, 8 runs a side, $22.72:

| Setup | Area items | Apps fully working | Apps using `by llm` |
|---|---|---|---|
| package | 6% | 0 of 8 | 5 of 8, all fail the area items |
| package minus `jac-byllm` | 56% | 4 of 8 | 0 of 8 |

Pre-registered Q (package beats package minus the skill): reject. decide.py names the guard
first: with the skill, the items outside the area are also 19 points lower; the area items are
50 points lower.

Read run by run, the minus apps that work never use Jac's AI feature: two call the OpenAI SDK from
a `.py` file, two send hand-written HTTP requests from Jac. The package's v5 gets students to write
`by llm`, then they call it in ways that crash (a `jid()` server error, a button stuck on
"Summarizing..."), the same failure E8's v3 fixed.

What it means. The skill does teach the Jac feature (5 of 8 vs 0 of 8 apps use it) but teaches a
broken way to call it, so as written it is worse than nothing for a user. This agrees with E8 and
H1, where v3 in its place gives 88% and 100% with every app using `by llm`. It is the strongest
case so far that the package's `jac-byllm` should be replaced by v3 (a change to that skill, which
D17 now produces as a patch). Merging stays Malitha's call.

What it shows about the method. The tests check what a user sees, so an app that skips the Jac
feature and calls a model another way passes. For a Jac skill lab that is a blind spot. After the
fact (not pre-registered) I rescored every byllm run counting an app's area items only if it uses
`by llm`: E8 88% vs 0%, H1 100% vs 19%, this test 0% vs 0%. E8 and H1 hold; here the minus side's
gain is all workarounds. Proposed D19: a test may name the Jac feature its area needs
(`judge/requires`, checked from the run's `jac_use`), and area items count only in apps that use
it. To be pre-registered before it is used on a verdict.

### D19 built: a test can require the area's Jac feature

`judge/requires` lists `jac_use` keys from `lab/jac_static.sh` (for byllm: `by_llm`). An app that
does not use them scores 0 on the area items in the forge, `live_status.py` and the sweep; other
items are untouched. Offline scenario 15: a skill whose apps pass the area items through a
workaround is rejected; with the check removed it is accepted, so the test catches it. No test on
disk has a `requires` file yet, so no earlier verdict changes. H3 keeps its pre-registered scoring;
I will report the feature-use view next to it, marked as secondary. From the next forge run on,
byllm tests get `judge/requires: by_llm` and the test writer will be asked to name the feature.

### H2b result: jac-graph, inconclusive at its cap

`2026-12-07-ablate-graph`, walkers practice test. Runs cost $2.10 to $2.60 here, so the $25 cap
stopped it at 7 and 6 runs ($31.00 with the runs already started). Not extended, as pre-registered.

| Setup | Area items | Apps fully working | Apps with a walker |
|---|---|---|---|
| package | 29% | 0 of 7 | 2 of 7 |
| package minus `jac-graph` | 58% | 1 of 6 | 1 of 6 |

Q: inconclusive (6 runs, the rule needs 8). The direction is again "without the skill is higher",
but on this test one setup ranged 25% to 75% in the sweep, so 6 runs cannot say. What can be said:
the preloaded `jac-graph` does not get students to use walkers (2 of 7 vs 1 of 6), and the test
does not need them (a shortest route works in plain functions). If walkers are the point of this
area, the test should say so with D19's `judge/requires: walkers`.

### H2c result: jac-webapp-auth-pages carries its area

`2026-12-07-ablate-auth-pages`, persistence practice test, 8 runs a side, $23.47:

| Setup | Area items | Apps fully working |
|---|---|---|
| package | 95% | 7 of 8 |
| package minus `jac-webapp-auth-pages` | 50% | 2 of 8 |

Q: accept, +45 points, p = 0.015. Read run by run: without the skill two apps crash on load
("Iterator value 4 is not an entry object") and three lose the login on refresh, failing every
"after refreshing" item.

### H2 overall: each skill's own value

| Skill | Its test | With / without | Verdict |
|---|---|---|---|
| `jac-byllm` v5 | byllm practice | 6% / 56% | reject: worse than no skill (its apps use `by llm` and crash; the others skip the feature) |
| `jac-graph` | walkers practice | 29% / 58% | inconclusive at the cost cap (7 and 6 runs) |
| `jac-webapp-auth-pages` | persistence practice | 95% / 50% | accept, +45 |

The package is not equally good everywhere, which is what Malitha suspected: one skill clearly
earns its place, one hurts, one cannot be told apart from noise at this size. It also shows why a
test should require the area's Jac feature (D19): two of the three "without" setups got their
points without it. $77.19 for H2 in all, against a $75 plan (the graph runs cost more than
estimated and the cap lets started runs finish).

### H3 first 8 runs: inconclusive, extended as the rule asks

8 runs a side, $31.04: package 22%, package + E8 v3 56% on area items, 0 of 8 apps fully working
on both sides. decide.py: inconclusive, +34 points, p = 0.085, "about 15 runs each would settle
it". H3's pre-registration set no "no extension" (H1 and H2 did), and the forge's final extends to
what the rule asks up to MAX_RUNS, so I extend to 15 a side, cap $80 in all (about $31 more; day
total stays under $150 of $200). Same question, same scoring.

### H3 result: the gain carries over to a bigger app

15 runs a side, $64.34 (test writing $7.62 more):

| Setup | Area items (AI) | Other items | Apps fully working | Apps using `by llm` |
|---|---|---|---|---|
| package | 22% | 41% | 0 of 15 | 14 of 15 |
| package + E8 v3 | 77% | 58% | 0 of 15 | 13 of 15 |

Q1: accept, +55 points, p = 0.001 (guard passed: other items rose). Feature-use view (secondary,
D19): 75% vs 22%, so the gain is not workarounds. Read run by run: without v3 most apps crash when
a message is saved (the AI-call bug v3 fixes); with v3 that is gone. No app is fully working on
either side because sharing never works: items 12, 13 and 16 ("the teammate sees the shared
message") failed in all 30 runs. That matches the sweep (sharing practice 0%) and E5/E6. In a
bigger app the weakest area caps everything, which a small single-area test cannot show.

What it means for the method: a skill proven on a small test kept most of its gain inside a
400-line app mixing four areas (+81 on the small exam, +55 here). A bigger mixed test is also a
cheap way to find which area breaks whole apps: here sharing.
