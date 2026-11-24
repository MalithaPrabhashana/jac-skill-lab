# Area: intent

Tasks whose prompt is what a user would type: one to three plain sentences that name no Jac
feature, no file and no function. Tests whether agents choose Jac's features and load the right
skills when nobody tells them to, which is what a top-level (intent) skill is for.

With no contract there is nothing for hidden tests to call, so grading is `lab/judge.sh`: a
separate agent uses the running app in a browser against `judge/checklist.md`, written in user
terms, and reports pass or fail per item. It never sees the code.

A checklist is trusted only after its gate: the reference passes every item and each
`judge/known-bad/<defect>` app fails exactly its item, twice each.

| Task | Checklist | Gate (2026-11-22) |
|---|---|---|
| tuning/intent-L4-01-linkednotes | 13 items | reference 13/13 twice; stale-note-page fails item 7, no-related item 8, ask-shows-nothing item 10, each twice; about $0.80 and 3 minutes a judging |

Limits: the judge cannot see defects with no visible effect (an endpoint open to callers who are
not logged in while the pages still guard), and it says nothing about the code; pair it with
name-free static checks. The sandbox has no real model, so the prompt cannot stay silent about
the model yet.

Real model (2026-11-22): `lab/llm_proxy.sh start` runs a proxy on the internal Docker network
`jsl-llm`; it forwards chat calls to GLM-5.3-Flash on Together with the key read from jacBuilder's
`.env`, and refuses every other path. With `SANDBOX_NET=jsl-llm`, student and judge containers
join that network with a dummy key and `OPENAI_API_BASE=http://jsl-llm:8080/v1`: they reach the
model and nothing else (internet blocked, the real key never inside). Checked: the reference app
with `Model(...)` in place of the mocks passed its typed-insight and tool test 3 of 3 against GLM,
and the judge scored it 13/13 with real answers. The OpenAI key in that `.env` has expired.

Skills: `skills/v1/jac-build-app` (2026-11-23), from the night's Pronet misses (private data read
as public, a named detail with no field) and Haiku never checking in the browser. See
`skills/HISTORY.md` and experiments/2026-11-22-intent.
