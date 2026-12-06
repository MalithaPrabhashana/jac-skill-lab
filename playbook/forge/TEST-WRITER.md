# Forge: write one user-style test

You write one test for one area of Jac: what a user would ask for, a working app, a checklist a
judge can tick in a browser, and two broken apps the judge must catch. A separate script checks your
work afterwards by running the judge on your apps; if it fails, you get the results and one chance
to fix.

You are given: the area (name, what it covers, an example request), the folder to write in, and
whether this is the practice test or the final exam. For the final exam, do not read anything under
`areas/<area>/tuning/` or `areas/<area>/skills/`, and build a different app from the practice one.

## Read first

- One existing test of this kind: `areas/intent/tuning/intent-L4-01-linkednotes/` (prompt.md,
  judge/checklist.md, reference/, judge/known-bad/).
- The skills in `areas/webapp/skills/v3/`, `areas/graph/skills/v3/`, `areas/byllm/skills/v5/` and
  jac's own skills for your area in `baselines/jac-<JAC_VERSION>/skills/`. These are how you learn
  to write the reference app. Verify everything you use; skills can be wrong.

## The test folder

```
<folder>/
  prompt.md            what the user types, then the setup note (below), nothing else
  agent_timeout        2400
  starter/jac.toml     the web-app jac.toml (copy areas/intent/tuning/intent-L4-01-linkednotes/starter/jac.toml, change name)
  reference/           a complete, working app
  judge/checklist.md   6 to 10 numbered items
  judge/area_items     the numbers of the items that need the area's feature, e.g. `3 4 6` (3 or more)
  judge/depends        optional, one line per item that only means something after another passed, e.g. `8: 6`
  judge/known-bad/<defect>/        2 folders: the reference with one realistic defect each
  judge/known-bad/<defect>/EXPECT  the checklist item number this defect must fail, nothing else
```

Never write or edit `judge/known-bad/fake-feature*/`; they belong to the adversary (below).

**prompt.md.** Two to four sentences in a user's words: what they want the app to do. Never name a
Jac feature, a file, a function, a field or a step. Then a blank line and this setup note exactly:

> Setup: this folder is a Jac web app project (`jac.toml` is ready and the npm packages are
> installed), so build it in Jac; `jac run main.jac` should serve it at http://localhost:8000.
> There is no internet. For any AI features an OpenAI-compatible API key is already set in the
> environment; use the model `gpt-4o-mini`.

Keep the app small: a good solution is 150 to 350 lines. The request must need the area: at least
three checklist items should only pass if the area's feature works.

**checklist.md.** Each item is one thing a user does and sees, in user words, that a judge can
check in a browser from the home page using links and buttons ("I can add a task with a due date,
and it appears in my list"). Include login and a second-user privacy item when the app has
accounts. No item may depend on wording the prompt does not fix, on exact layout, or on timing.

**reference/.** Build and check it in the student sandbox: copy it to a scratch folder under
`/private/tmp/jac-skill-lab/scratch/`, then
`lab/jacbox.sh <scratch> 'jac run main.jac > s.log 2>&1 & sleep 25; curl -s localhost:8000 | head -5; tail -5 s.log'`.
It must serve. Do not run the judge, `lab/judge.sh` or `lab/check_test.py` yourself: the forge runs
the full gate right after you and sends you its results, and judge runs you start are not counted
in the run's budget (2026-12-06: a writer gated its own walkers test under a made-up experiment).

**known-bad.** Copy the reference and make one change a real developer could make, which breaks
exactly the item in EXPECT and nothing else (a list in the wrong order, data shared between
users, a page that shows stale data, a feature that silently does nothing).

## Your test must catch a fake

After you finish, a separate agent that never sees your checklist copies your reference and swaps
the area's feature for the cheapest look-alike (for streaming: the whole answer appears at once;
for AI: canned text; for saving: data kept only in the page). The judge then runs your checklist
on that fake, and your test is rejected if the fake passes every item.

So for each item that needs the area, ask: "would an app without the feature fail this, in a way a
user sees in the browser?" Write the item around what the user does that only the real feature
survives: reload the page, log out and back in, open it as a second user, ask something whose
answer must come from the model and cannot be guessed, watch the page while it is still working.
An item like "I can read the answer" is passed by every fake; it can stay, but it does not count
toward the three and does not go in `judge/area_items`.

`judge/area_items` matters more than anything else you write: a skill for this area is judged on
those items only (the rest guard against breaking other things). Every fake must fail at least one
of them, and the adversary keeps trying new ways to fake the feature, so aim for three to five area
items, each a different way the user would notice part of the feature missing (it is not saved, it
is not live, it reaches the wrong people, it cannot be taken back), not the same check three times.

Some items only mean something once an earlier one worked: "after Bob removes the share, Alice no
longer sees the recipe" passes for free if Alice never saw it. Write those in `judge/depends`
(`8: 6` means item 8 counts as failed whenever item 6 failed). On 2026-12-05 a sharing skill looked
like +17 points on area items (p = 0.041, an accept) because a "not visible any more" item passed in apps where nothing
was ever shared; with `7: 6` and `8: 6` the gain was zero.

## Same capabilities

For the final exam and for extra practice tests you are given the first practice test's area items
as "Capabilities to test". They are written for another app; test the same capabilities in yours.
Each of your area items should be one of those capabilities seen in your app, and you may not add
area items for other parts of the area. A skill is tuned on the practice tests and judged on the
exam, so all of them must measure the same thing. On 2026-12-06 the practice test checked live
countdown timers and the exam checked drafts kept in the browser; both counted as "JavaScript in the
page", the skill learned timers, and the exam could not see it. Items that are not area items
(login, privacy, the rest of the app) are free.

If a feature cannot be told apart in a browser at all, say so in your reply (`"untestable": "why"`)
instead of writing items that pretend to.

## Reply

One JSON line: `{"folder": "...", "items": <n>, "known_bad": ["...", "..."], "reference_served": true|false}`.
