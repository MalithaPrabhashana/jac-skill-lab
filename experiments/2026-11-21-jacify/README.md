# 2026-11-21 jacify

Question: can a short top-level "jacify" skill, sitting on top of the area skills, get an agent to
convert a polyglot repo (Python server, React client, LLM call) into a proper Jac web app?

Task: `areas/jacify/tuning/jacify-L4-01-linkednotes` (see `areas/jacify/AREA.md`). Behaviour is
graded by the linked-notes tests and browser checks; "proper" by five `jacify:` checks.

Plan:

1. `baseline`: none, today-all, new-all-v3, 3 runs each. Read every transcript.
2. A held-out jacify task written by a separate agent (`areas/jacify/heldout/`), not opened by me.
3. Jacify skill v1 from the baseline mistakes, checked in the container; arm `jacify-v1`.
4. `v1`: jacify-v1 on the practice task, 3 runs.
5. `final`: today-all, new-all-v3, jacify-v1 on the held-out task, 3 runs each.

Student budget for the experiment: $120.

## Results

Spend: $104.20 for 18 student runs (baseline $79.70, v1 $7.87, final $16.63).

### Baseline, practice task (jacify-L4-01-linkednotes, 3 runs per arm)

| Arm | Pass | Turns/run | Cost/run | Total tokens | Peak context | Output tokens |
|---|---|---|---|---|---|---|
| none | 0/3 | 298.0 | $16.96 | 70.4M | 407k | 137k |
| today-all (19,344 words) | 3/3 | 165.7 | $6.21 | 22.7M | 252k | 83k |
| new-all-v3 (2,968 words) | 3/3 | 123.0 | $3.39 | 11.8M | 156k | 56k |

Every run in every arm passed all five `jacify:` checks: with or without skills, agents removed the
glue and used the graph, by llm and direct calls. The no-skill runs failed on the pages (signup,
routing, logout), after 96 to 138 shell calls searching jac's install each. So on this task the
skills' job is getting a working app cheaply, not avoiding a line-by-line translation.

Where the skill arms' turns went: 29 to 38 `jac browse` calls re-checking pages, and 3 to 14
searches of jac's install for plain Jac the area skills do not show: try/except, deleting a node
with its edges, testing endpoints as logged-in users (one run ran `strings` on the jac binary).

### Jacify skill v1

`areas/jacify/skills/v1/jac-jacify` (586 words): a table mapping each kind of glue to the Jac
feature and the area skill that has the detail, the order to work in, and the plain Jac above.
Every new example was run in the container (try/except, `del` removing a node's edges, the
JacTestClient login test). Arm `jacify-v1` = new-all-v3 + jac-jacify.

| Practice task | Pass | Turns/run | Cost/run | Total tokens | Peak context |
|---|---|---|---|---|---|
| new-all-v3 (baseline) | 3/3 | 123.0 (96 to 160) | $3.39 | 11.8M | 156k |
| jacify-v1 | 3/3 | 105.3 (99 to 114) | $2.62 | 8.8M | 139k |

### Final exam, held-out task (jacify-L4-02-contactweb, written by a separate agent, 3 runs per arm)

| Arm | Pass | Turns/run | Cost/run | Total tokens | Peak context | Install searches/run |
|---|---|---|---|---|---|---|
| new-all-v3 | 2/3 | 107.0 (82 to 136) | $2.97 | 9.9M | 151k | 0 to 22 |
| jacify-v1 | 3/3 | 105.0 (89 to 124) | $2.58 | 8.6M | 133k | 2 to 4 |

today-all was dropped from the final for budget; the baseline had already compared it.

The failing new-all-v3 run made the model's search tool `def:pub`, so it answered callers who
were not logged in (2 auth tests). One run; the jacify skill does not mention this either.

### The hierarchy question

In all 6 jacify-v1 runs the agent loaded `jac-jacify` first and then every area skill it names
(web app, auth pages, graph, byLLM, multi-file). A top skill that points down by name was followed
every time, one hop deep.

### What this does and does not show

- Shows: the top skill is followed, and it cuts searching and spread; v1 was never worse.
- Does not show a clear turn saving: on the held-out task 105 vs 107 turns with overlapping
  ranges. Cost and tokens are 13 to 23% lower, a hint at 3 runs per arm.
- Our jacify checks did not separate the arms: agents with any skills already jacify properly
  on an app this size. A harder test needs a messier original (more layers of glue, a bigger
  repo, a second language on the server) or checks on code quality beyond glue removal.
- Not done: a control showing a run without the skill hits the searches the skill removes in
  the same files; real repos; Jason's view of the five checks.
