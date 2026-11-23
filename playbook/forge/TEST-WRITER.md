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
  judge/known-bad/<defect>/        2 folders: the reference with one realistic defect each
  judge/known-bad/<defect>/EXPECT  the checklist item number this defect must fail, nothing else
```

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
It must serve. You may run the judge on it yourself:
`SANDBOX_NET=jsl-llm lab/judge.sh <folder>/reference <folder>/judge/checklist.md` (about $1, 4 minutes).

**known-bad.** Copy the reference and make one change a real developer could make, which breaks
exactly the item in EXPECT and nothing else (a list in the wrong order, data shared between
users, a page that shows stale data, a feature that silently does nothing).

## Reply

One JSON line: `{"folder": "...", "items": <n>, "known_bad": ["...", "..."], "reference_served": true|false}`.
