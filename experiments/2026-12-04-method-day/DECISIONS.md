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
