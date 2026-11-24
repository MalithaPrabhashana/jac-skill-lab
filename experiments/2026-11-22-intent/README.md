# 2026-11-22 intent: user-style prompts

Question: when the prompt is what a user would type (two or three sentences, no Jac feature
named), do agents with the feature skills build a working app that uses Jac's features? If not,
does a top-level intent skill close the gap?

Earlier task prompts were page-long contracts that named the pieces, so the prompt did the top
skill's job. Here grading is `lab/judge.sh` (a judge agent uses the app in a browser against a
user-terms checklist, gated on known-good and known-bad apps), `lab/jac_static.sh` (name-free
checks of how Jac is used) and tokens. Apps call a real model (GLM-5.3-Flash) through
`lab/llm_proxy.sh`; `SANDBOX_NET=jsl-llm`.

Plan: `explore` (feature skills only, 5 runs); if agents fall short, an intent skill from what
went wrong, a retest, and a second app. Student budget $90; judging is about $0.80 a run on top.

## Results (2026-11-23)

Every app is judged by judge v2 (below). Judged = checklist items passed; full = all items.
Student cost is per run; judging adds about $0.80 (notes) to $1.40 (Pronet) a run.

| Setup | App | Full passes | Mean items | Student $ / run | Turns (median) |
|---|---|---|---|---|---|
| Sonnet, feature skills (new-all-v3) | notes | 5/5 | 13.0/13 | 2.46 | 96 |
| Sonnet, today's skills (19k words) | notes | 5/5 | 13.0/13 | 8.16 | 199 |
| Sonnet, feature + build-an-app v1 | notes | 3/3 | 13.0/13 | 2.39 | 76 |
| Sonnet, feature skills | Pronet | 3/5 | 15.6/16 | 3.69 | 90 |
| Sonnet, feature + build-an-app v1 | Pronet | 3/5 | 13.2/16 | 5.42 | 126 |
| Haiku, feature skills | notes | 0/5 | 3.0/13 | 0.69 | 57 |
| Haiku, feature + build-an-app v1 (never loaded) | notes | 1/5 | 7.2/13 | 0.85 | 82 |

How Jac is used (`jac_static.sh`): every Sonnet app keeps its data in nodes and edges, calls the
model with `by llm` and the real model, with no SQL, hand-written HTTP or hand-parsed JSON. No
Sonnet app used a walker; related notes and friends of friends are edge-query loops. Haiku used
walkers in 4 of 10 apps.

What failed:
- Pronet, feature skills: run 1 read "a personal LinkedIn" as a shared network (people `def:pub`,
  a second user sees them); run 3 has no job-title field.
- Pronet, with the skill: run 4's jobs cannot be opened; run 5's add-person form sends an empty
  body (422), so 13 items fail, after 259 turns and 119 browser commands.
- Haiku: client code that crashes or does nothing (inputs disabled with the value "true", "dict is
  not a function", "Iterator value s is not an entry object", Add Note sends no request), and
  one app that `jac build` rejects with "Cannot assign list[Note] to JSX prop of type list[Note]".

The skill fixed both Pronet misses it was written for: item 15 (a second user sees nothing) passed in
5 of 5 skill runs and item 10 (job title) in every run that reached it. Pronet's average still fell
because run 5's add-person form failed for the judge. That student reported the jac dev server drops
a page's function parameters on its first compile ("field required") and worked around it; the
judge's fresh server likely hit the same thing. Not yet verified or filed.

Haiku never loaded the skill (0 of 5 runs; every Sonnet run loaded it first). Its higher scores with
that arm (mean 3.0 to 7.2) are therefore not from the skill's text and are most likely run-to-run
variance at 5 runs. Next step for Haiku: a description that gets it loaded, then measure again.
For Sonnet the skill adds cost (Pronet $3.69 to $5.42 a run) without a measurable gain at 5 runs.

Today's skills reach the same result as the feature skills on notes at 3.3x the cost.

### Judge v2 (fixed during the night)

- 7 of 20 apps first came back "not served". `jac build` (0.39.2) leaves a stale
  `~/.cache/jac/pg/main/postmaster.pid`; in a fresh container the pid is soon reused, so the next
  `jac run` thinks Postgres is mid-shutdown and never serves. Each of those apps serves in about
  20 s with `jac run main.jac` alone. The judge now builds in a copy with its own HOME, records
  `build_ok`, and serves with `jac run` only, which is all the prompt promises. Possible jac bug,
  not yet checked outside the container or filed.
- The judge typed addresses like `/people` that some apps do not have and failed item 1 on the
  blank page. It now starts at the home page and moves with links and buttons only.
- Re-gated on Pronet: reference 16/16; stale-person-page fails item 7, one-way-connections item 8,
  feed-oldest-first item 11. Every Pronet and Haiku baseline run was re-judged with v2
  (`rejudge/v2/`); the notes Sonnet runs, all 13/13 under v1, were not.

Spend: students $113.55 (cap $150); judging and re-judging about $62 more.
